using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity;
using distant.Data;
using distant.Models;
using distant.Services;
using System.Security.Claims;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using System.Text.Json;

namespace distant.Controllers.API.@public
{
    [Route("api/student")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme, Roles = "Student")]
    public class ApiStudentController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly UserActionService _actionService;
        private readonly UserManager<User> _userManager;

        public ApiStudentController(AppDbContext context, UserActionService actionService, UserManager<User> userManager)
        {
            _context = context;
            _actionService = actionService;
            _userManager = userManager;
        }

        [HttpGet("lessons")]
        public async Task<IActionResult> GetLessons()
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var student = await _context.Students
                .Include(s => s.Group)
                .FirstOrDefaultAsync(s => s.Id == userId);

            if (student == null || student.Group == null)
                return NotFound("Group not found");

            var lessons = await _context.Lessons
                .Where(l => l.Groups.Any(g => g.Id == student.GroupId))
                .Include(l => l.Lecturer)
                .Include(l => l.Materials)
                .Include(l => l.Tests)
                .Select(l => new
                {
                    l.Id,
                    l.Name,
                    LecturerName = l.Lecturer != null 
                        ? $"{l.Lecturer.LastName} {l.Lecturer.FirstName} {l.Lecturer.MiddleName}".Trim()
                        : "Не назначен",
                    MaterialsCount = l.Materials.Count,
                    TestsCount = l.Tests.Count
                })
                .ToListAsync();

            return Ok(lessons);
        }

        [HttpGet("lesson/{id}")]
        public async Task<IActionResult> GetLesson(int id)
        {
            // ВАЖНО: Загружаем Groups!
            var lesson = await _context.Lessons
                .Include(l => l.Materials)
                .Include(l => l.Tests)
                .Include(l => l.Groups)  // ← ЭТО ОБЯЗАТЕЛЬНО!
                .FirstOrDefaultAsync(l => l.Id == id);

            if (lesson == null) return NotFound();

            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var student = await _context.Students
                .Include(s => s.Group)
                .FirstOrDefaultAsync(s => s.Id == userId);

            if (student == null || student.Group == null)
                return NotFound("Student or group not found");

            // Теперь lesson.Groups НЕ null → проверка работает
            if (!lesson.Groups.Any(g => g.Id == student.Group.Id))
                return Forbid();

            return Ok(new
            {
                lesson.Id,
                lesson.Name,
                Materials = lesson.Materials.Select(m => new { m.Id, m.Title }),
                Tests = lesson.Tests.Select(t => new { t.Id, t.Title, t.IsOpen })
            });
        }

        [HttpPost("test/{testId}/submit")]
        public async Task<IActionResult> SubmitTest(int testId, [FromBody] Dictionary<string, string> answers)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var student = await _context.Students.FirstOrDefaultAsync(s => s.Id == userId);
            if (student == null) return NotFound();

            var test = await _context.Tests.Include(t => t.Questions).FirstOrDefaultAsync(t => t.Id == testId);
            if (test == null || !test.IsOpen) return BadRequest("Test not available");

            var existing = await _context.TestResults.AnyAsync(r => r.StudentId == student.Id && r.TestId == testId);
            if (existing) return BadRequest("Already submitted");

            int score = 0;
            foreach (var q in test.Questions)
            {
                var questionIdStr = q.Id.ToString();
                if (answers.ContainsKey(questionIdStr) && answers[questionIdStr] == q.CorrectAnswer)
                    score++;
            }

            _context.TestResults.Add(new()
            {
                StudentId = student.Id,
                TestId = test.Id,
                Score = score
            });
            await _context.SaveChangesAsync();

            // Логирование прохождения теста
            var user = await _userManager.FindByIdAsync(student.Id.ToString());
            await _actionService.LogActionAsync(
                student.Id,
                user?.UserName ?? "Unknown",
                "SubmitTest",
                $"Пройден тест: {test.Title}, результат: {score}/{test.Questions.Count}",
                JsonSerializer.Serialize(new { testId = test.Id, score, max = test.Questions.Count })
            );

            return Ok(new { score, max = test.Questions.Count });
        }

        [HttpGet("results")]
        public async Task<IActionResult> GetResults()
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var results = await _context.TestResults
                .Include(r => r.Test).ThenInclude(t => t.Lesson)
                .Where(r => r.StudentId == userId)
                .Select(r => new
                {
                    r.Test.Title,
                    Lesson = r.Test.Lesson.Name,
                    r.Score,
                    MaxScore = r.Test.Questions.Count
                })
                .ToListAsync();

            return Ok(results);
        }

        [HttpGet("test/{id}")]
        public async Task<IActionResult> GetTest(int id)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var student = await _context.Students
                .Include(s => s.Group)
                .FirstOrDefaultAsync(s => s.Id == userId);

            if (student == null || student.Group == null)
                return NotFound("Student or group not found");

            var test = await _context.Tests
                .Include(t => t.Questions)
                .Include(t => t.Lesson)
                .ThenInclude(l => l.Groups)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (test == null)
                return NotFound("Test not found");

            // Проверяем, доступен ли тест для группы студента
            if (!test.Lesson.Groups.Any(g => g.Id == student.GroupId))
                return Forbid("Test not available for your group");

            // Проверяем, открыт ли тест
            if (!test.IsOpen)
                return BadRequest(new { error = "TestClosed", message = "Тест закрыт" });

            // Проверяем, не пройден ли уже тест
            var existingResult = await _context.TestResults
                .AnyAsync(r => r.StudentId == student.Id && r.TestId == id);

            if (existingResult)
                return BadRequest(new { error = "TestAlreadyTaken", message = "Тест уже пройден" });

            return Ok(new
            {
                test.Id,
                test.Title,
                test.LessonId,
                test.IsOpen,
                Questions = test.Questions.Select(q => new
                {
                    q.Id,
                    q.Text,
                    q.Options,
                    q.TestId
                })
            });
        }

        [HttpGet("material/{id}")]
        public async Task<IActionResult> GetMaterial(int id)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var student = await _context.Students
                .Include(s => s.Group)
                .FirstOrDefaultAsync(s => s.Id == userId);

            if (student == null || student.Group == null)
                return NotFound("Student or group not found");

            var material = await _context.Materials
                .Include(m => m.Lesson)
                .ThenInclude(l => l.Groups)
                .FirstOrDefaultAsync(m => m.Id == id);

            if (material == null)
                return NotFound("Material not found");

            // Проверяем, доступен ли материал для группы студента
            if (!material.Lesson.Groups.Any(g => g.Id == student.GroupId))
                return Forbid("Material not available for your group");

            return Ok(new
            {
                material.Id,
                material.LessonId,
                material.Title,
                material.Content
            });
        }
    }
}