using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using distant.Data;
using distant.Models;
using distant.Services;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace distant.Controllers.Api
{
    [Route("api/feedback")]
    [ApiController]
    public class ApiFeedbackController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly UserActionService _actionService;
        private readonly UserManager<User> _userManager;

        public ApiFeedbackController(AppDbContext context, UserActionService actionService, UserManager<User> userManager)
        {
            _context = context;
            _actionService = actionService;
            _userManager = userManager;
        }

        [HttpPost]
        [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme)]
        public async Task<IActionResult> Submit([FromBody] Feedback feedback)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var user = await _userManager.FindByIdAsync(userId.ToString());
            
            feedback.DateSubmitted = DateTime.Now;
            _context.Feedbacks.Add(feedback);
            await _context.SaveChangesAsync();
            
            await _actionService.LogActionAsync(
                userId,
                user?.UserName ?? "Unknown",
                "SubmitFeedback",
                "Отправлен отзыв"
            );
            
            return Ok();
        }

        [HttpGet]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> GetAll()
        {
            var feedbacks = await _context.Feedbacks.ToListAsync();
            return Ok(feedbacks);
        }
    }
}