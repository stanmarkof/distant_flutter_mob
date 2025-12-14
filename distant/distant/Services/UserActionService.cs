using distant.Data;
using distant.Models;
using Microsoft.EntityFrameworkCore;

namespace distant.Services
{
    public class UserActionService
    {
        private readonly AppDbContext _context;

        public UserActionService(AppDbContext context)
        {
            _context = context;
        }

        public async Task LogActionAsync(int userId, string userName, string actionType, string description, string? additionalData = null)
        {
            var action = new UserAction
            {
                UserId = userId,
                UserName = userName,
                ActionType = actionType,
                Description = description,
                Timestamp = DateTime.Now,
                AdditionalData = additionalData
            };

            _context.UserActions.Add(action);
            await _context.SaveChangesAsync();
        }

        public async Task<List<UserAction>> GetUserActionsAsync(int? userId = null, DateTime? startDate = null, DateTime? endDate = null)
        {
            var query = _context.UserActions.AsQueryable();

            if (userId.HasValue)
            {
                query = query.Where(a => a.UserId == userId.Value);
            }

            if (startDate.HasValue)
            {
                query = query.Where(a => a.Timestamp >= startDate.Value);
            }

            if (endDate.HasValue)
            {
                query = query.Where(a => a.Timestamp <= endDate.Value);
            }

            return await query.OrderByDescending(a => a.Timestamp).ToListAsync();
        }

        public async Task<Dictionary<string, int>> GetActionsByTypeAsync(DateTime? startDate = null, DateTime? endDate = null)
        {
            var query = _context.UserActions.AsQueryable();

            if (startDate.HasValue)
            {
                query = query.Where(a => a.Timestamp >= startDate.Value);
            }

            if (endDate.HasValue)
            {
                query = query.Where(a => a.Timestamp <= endDate.Value);
            }

            return await query
                .GroupBy(a => a.ActionType)
                .ToDictionaryAsync(g => g.Key, g => g.Count());
        }
    }
}

