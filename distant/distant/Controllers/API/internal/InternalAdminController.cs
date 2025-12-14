using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using distant.Data;
using distant.Models;
using distant.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using System.Security.Claims;

namespace distant.Controllers.Api.Internal
{
    [Route("api/internal/admin")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme, Roles = "Admin")]
    public class InternalAdminController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly UserManager<User> _userManager;
        private readonly UserActionService _actionService;

        public InternalAdminController(AppDbContext context, UserManager<User> userManager, UserActionService actionService)
        {
            _context = context;
            _userManager = userManager;
            _actionService = actionService;
        }

        [HttpGet("users")]
        public async Task<IActionResult> GetUsers()
        {
            var users = await _context.Users
                .Select(u => new
                {
                    u.Id,
                    u.UserName,
                    u.Email,
                    u.FirstName,
                    u.LastName,
                    u.MiddleName,
                    Role = _context.UserRoles
                        .Where(ur => ur.UserId == u.Id)
                        .Join(_context.Roles, ur => ur.RoleId, r => r.Id, (ur, r) => r.Name)
                        .FirstOrDefault()
                })
                .ToListAsync();

            var result = new List<object>();
            foreach (var user in users)
            {
                string? groupName = null;
                var student = await _context.Students
                    .Include(s => s.Group)
                    .FirstOrDefaultAsync(s => s.Id == user.Id);

                if (student != null && student.Group != null)
                {
                    groupName = student.Group.Name;
                }

                result.Add(new
                {
                    user.Id,
                    user.UserName,
                    user.Email,
                    user.FirstName,
                    user.LastName,
                    user.MiddleName,
                    user.Role,
                    GroupName = groupName
                });
            }

            return Ok(result);
        }

        [HttpGet("groups")]
        public async Task<IActionResult> GetGroups()
        {
            var groups = await _context.Groups
                .Select(g => new { g.Id, g.Name })
                .ToListAsync();

            return Ok(groups);
        }

        [HttpPost("group")]
        public async Task<IActionResult> CreateGroup([FromBody] Group group)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            _context.Groups.Add(group);
            await _context.SaveChangesAsync();
            return Ok(new { group.Id, group.Name });
        }

        [HttpPost("user/{userId}/role")]
        public async Task<IActionResult> ChangeUserRole(int userId, [FromBody] ChangeRoleDto dto)
        {
            var user = await _userManager.FindByIdAsync(userId.ToString());
            if (user == null) return NotFound();

            var currentRoles = await _userManager.GetRolesAsync(user);
            await _userManager.RemoveFromRolesAsync(user, currentRoles);

            if (!string.IsNullOrEmpty(dto.NewRole))
            {
                await _userManager.AddToRoleAsync(user, dto.NewRole);
            }

            // Привязка к группе, если это студент
            if (dto.NewRole == "Student" && dto.GroupId.HasValue)
            {
                var student = await _context.Users.OfType<Student>()
                    .FirstOrDefaultAsync(s => s.Id == userId);
                if (student != null)
                {
                    student.GroupId = dto.GroupId.Value;
                    _context.Entry(student).State = EntityState.Modified;
                    await _context.SaveChangesAsync();
                }
            }

            return Ok(new { message = "Role changed" });
        }

        [HttpDelete("user/{userId}")]
        public async Task<IActionResult> DeleteUser(int userId)
        {
            var user = await _userManager.FindByIdAsync(userId.ToString());
            if (user == null) return NotFound();

            var result = await _userManager.DeleteAsync(user);
            if (result.Succeeded)
            {
                return Ok();
            }
            return BadRequest(result.Errors);
        }

        [HttpGet("verification-code")]
        public async Task<IActionResult> GetVerificationCode()
        {
            var appSetting = await _context.AppSettings.FindAsync(1);
            if (appSetting == null) return NotFound();

            return Ok(new { CurrentVerificationCode = appSetting.VerificationCode });
        }

        [HttpPost("verification-code")]
        public async Task<IActionResult> ChangeVerificationCode([FromBody] ChangeVerificationCodeDto dto)
        {
            if (dto.NewVerificationCode != dto.ConfirmNewVerificationCode)
                return BadRequest("Codes do not match");

            var appSetting = await _context.AppSettings.FindAsync(1);
            if (appSetting == null) return NotFound();

            appSetting.VerificationCode = dto.NewVerificationCode;
            await _context.SaveChangesAsync();

            return Ok();
        }

        [HttpGet("feedbacks")]
        public async Task<IActionResult> GetFeedbacks()
        {
            try
            {
                var feedbacks = await _context.Feedbacks
                    .OrderByDescending(f => f.DateSubmitted)
                    .Select(f => new
                    {
                        f.Id,
                        f.UserName,
                        f.Email,
                        f.Message,
                        f.DateSubmitted
                    })
                    .ToListAsync();

                return Ok(feedbacks);
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { error = ex.Message });
            }
        }

        [HttpDelete("feedback/{id}")]
        public async Task<IActionResult> DeleteFeedback(int id)
        {
            var feedback = await _context.Feedbacks.FindAsync(id);
            if (feedback == null) return NotFound();

            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var user = await _userManager.FindByIdAsync(userId.ToString());
            
            _context.Feedbacks.Remove(feedback);
            await _context.SaveChangesAsync();
            
            await _actionService.LogActionAsync(
                userId,
                user?.UserName ?? "Unknown",
                "DeleteFeedback",
                $"Удален отзыв ID: {id}"
            );
            
            return Ok();
        }

        [HttpGet("statistics")]
        public async Task<IActionResult> GetStatistics([FromQuery] DateTime? startDate, [FromQuery] DateTime? endDate, [FromQuery] int? userId)
        {
            var actions = await _actionService.GetUserActionsAsync(userId, startDate, endDate);

            var totalActions = actions.Count;
            var actionsByType = await _actionService.GetActionsByTypeAsync(startDate, endDate);

            var actionsByUser = actions.GroupBy(a => new { a.UserId, a.UserName })
                .Select(g => new
                {
                    g.Key.UserId,
                    g.Key.UserName,
                    ActionCount = g.Count()
                })
                .OrderByDescending(x => x.ActionCount)
                .Take(10)
                .ToList();

            var recentActions = actions.Take(50).Select(a => new
            {
                a.Id,
                a.UserId,
                a.UserName,
                a.ActionType,
                a.Description,
                a.Timestamp
            }).ToList();

            return Ok(new
            {
                totalActions,
                actionsByType,
                actionsByUser,
                recentActions
            });
        }
    }

    public class ChangeRoleDto
    {
        public string NewRole { get; set; } = "";
        public int? GroupId { get; set; }
    }

    public class ChangeVerificationCodeDto
    {
        public string NewVerificationCode { get; set; } = "";
        public string ConfirmNewVerificationCode { get; set; } = "";
    }
}