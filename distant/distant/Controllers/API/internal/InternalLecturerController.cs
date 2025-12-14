using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using distant.Data;
using System.Security.Claims;
using distant.Models;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Newtonsoft.Json;

namespace distant.Controllers.Api.Internal
{
    [Route("api/internal/lecturer")]
    [ApiController]
    [Authorize(AuthenticationSchemes = JwtBearerDefaults.AuthenticationScheme, Roles = "Lecturer")]
    public class InternalLecturerController : ControllerBase
    {
        private readonly AppDbContext _context;

        public InternalLecturerController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet("groups")]
        public async Task<IActionResult> GetGroups()
        {
            var groups = await _context.Groups
                .Select(g => new { g.Id, g.Name })
                .ToListAsync();

            return Ok(groups);
        }

        [HttpGet("lessons")]
        public async Task<IActionResult> GetLessons()
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var lessons = await _context.Lessons
                .Where(l => l.LecturerId == userId)
                .Include(l => l.Groups)
                .Select(l => new
                {
                    l.Id,
                    l.Name,
                    Groups = l.Groups.Select(g => new { g.Id, g.Name }).ToList()
                })
                .ToListAsync();

            return Ok(lessons);
        }

        [HttpGet("lesson/{id}")]
        public async Task<IActionResult> GetLesson(int id)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var lesson = await _context.Lessons
                .Include(l => l.Groups)
                .Include(l => l.Materials)
                .Include(l => l.Tests)
                .FirstOrDefaultAsync(l => l.Id == id && l.LecturerId == userId);

            if (lesson == null) return NotFound();

            return Ok(new
            {
                lesson.Id,
                lesson.Name,
                Groups = lesson.Groups.Select(g => new { g.Id, g.Name }),
                Materials = lesson.Materials.Select(m => new { m.Id, m.Title, m.Content }),
                Tests = lesson.Tests.Select(t => new { t.Id, t.Title, t.IsOpen })
            });
        }

        [HttpPost("lesson")]
        public async Task<IActionResult> CreateLesson([FromBody] CreateLessonDto dto)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));

            var lesson = new Lesson
            {
                Name = dto.Name,
                LecturerId = userId,
                Groups = await _context.Groups
                    .Where(g => dto.GroupIds.Contains(g.Id))
                    .ToListAsync()
            };

            _context.Lessons.Add(lesson);
            await _context.SaveChangesAsync();

            return Ok(new { lesson.Id, lesson.Name });
        }

        [HttpPut("lesson/{id}")]
        public async Task<IActionResult> UpdateLesson(int id, [FromBody] UpdateLessonDto dto)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var lesson = await _context.Lessons
                .Include(l => l.Groups)
                .FirstOrDefaultAsync(l => l.Id == id && l.LecturerId == userId);

            if (lesson == null) return NotFound();

            lesson.Name = dto.Name;
            lesson.Groups = await _context.Groups
                .Where(g => dto.GroupIds.Contains(g.Id))
                .ToListAsync();

            await _context.SaveChangesAsync();
            return Ok();
        }

        [HttpDelete("lesson/{id}")]
        public async Task<IActionResult> DeleteLesson(int id)
        {
            var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier));
            var lesson = await _context.Lessons
                .FirstOrDefaultAsync(l => l.Id == id && l.LecturerId == userId);

            if (lesson == null) return NotFound();

            _context.Lessons.Remove(lesson);
            await _context.SaveChangesAsync();
            return Ok();
        }

        [HttpPost("material")]
        public async Task<IActionResult> CreateMaterial([FromBody] CreateMaterialDto dto)
        {
            var material = new Material
            {
                LessonId = dto.LessonId,
                Title = dto.Title,
                Content = dto.Content
            };

            _context.Materials.Add(material);
            await _context.SaveChangesAsync();

            return Ok(new { material.Id });
        }

        [HttpPut("material/{id}")]
        public async Task<IActionResult> UpdateMaterial(int id, [FromBody] UpdateMaterialDto dto)
        {
            var material = await _context.Materials.FindAsync(id);
            if (material == null) return NotFound();

            material.Title = dto.Title;
            material.Content = dto.Content;
            await _context.SaveChangesAsync();

            return Ok();
        }

        [HttpDelete("material/{id}")]
        public async Task<IActionResult> DeleteMaterial(int id)
        {
            var material = await _context.Materials.FindAsync(id);
            if (material == null) return NotFound();

            _context.Materials.Remove(material);
            await _context.SaveChangesAsync();
            return Ok();
        }

        [HttpPost("test")]
        public async Task<IActionResult> CreateTest([FromBody] CreateTestDto dto)
        {
            var test = new Test
            {
                Title = dto.Title,
                LessonId = dto.LessonId,
                IsOpen = false
            };

            _context.Tests.Add(test);
            await _context.SaveChangesAsync();

            return Ok(new { test.Id });
        }

        [HttpGet("test/{id}")]
        public async Task<IActionResult> GetTest(int id)
        {
            var test = await _context.Tests
                .Include(t => t.Questions)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (test == null) return NotFound();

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
                    q.CorrectAnswer
                })
            });
        }

        [HttpPost("test/{id}/question")]
        public async Task<IActionResult> AddQuestion(int id, [FromBody] CreateQuestionDto dto)
        {
            var question = new Question
            {
                TestId = id,
                Text = dto.Text,
                Options = JsonConvert.SerializeObject(dto.Options),
                CorrectAnswer = dto.CorrectAnswer
            };

            _context.Questions.Add(question);
            await _context.SaveChangesAsync();

            return Ok(new { question.Id });
        }

        [HttpPost("test/{id}/open")]
        public async Task<IActionResult> OpenTest(int id)
        {
            var test = await _context.Tests.FindAsync(id);
            if (test == null) return NotFound();

            test.IsOpen = true;
            await _context.SaveChangesAsync();
            return Ok();
        }

        [HttpPost("test/{id}/close")]
        public async Task<IActionResult> CloseTest(int id)
        {
            var test = await _context.Tests.FindAsync(id);
            if (test == null) return NotFound();

            test.IsOpen = false;
            await _context.SaveChangesAsync();
            return Ok();
        }

        [HttpGet("test/{id}/results")]
        public async Task<IActionResult> GetTestResults(int id)
        {
            var test = await _context.Tests
                .Include(t => t.Questions)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (test == null) return NotFound();

            var results = await _context.TestResults
                .Include(r => r.Student)
                .Include(r => r.Student.Group)
                .Where(r => r.TestId == id)
                .Select(r => new
                {
                    StudentId = r.Student.Id,
                    FirstName = r.Student.FirstName,
                    LastName = r.Student.LastName,
                    GroupName = r.Student.Group != null ? r.Student.Group.Name : null,
                    Score = r.Score,
                    MaxScore = test.Questions.Count
                })
                .ToListAsync();

            return Ok(new { TestTitle = test.Title, Results = results });
        }
    }

    public class CreateLessonDto
    {
        public string Name { get; set; } = "";
        public int[] GroupIds { get; set; } = [];
    }

    public class UpdateLessonDto
    {
        public string Name { get; set; } = "";
        public int[] GroupIds { get; set; } = [];
    }

    public class CreateMaterialDto
    {
        public int LessonId { get; set; }
        public string Title { get; set; } = "";
        public string Content { get; set; } = "";
    }

    public class UpdateMaterialDto
    {
        public string Title { get; set; } = "";
        public string Content { get; set; } = "";
    }

    public class CreateTestDto
    {
        public string Title { get; set; } = "";
        public int LessonId { get; set; }
    }

    public class CreateQuestionDto
    {
        public string Text { get; set; } = "";
        public List<string> Options { get; set; } = new();
        public string CorrectAnswer { get; set; } = "";
    }
}