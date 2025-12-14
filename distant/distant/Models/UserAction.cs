namespace distant.Models
{
    public class UserAction
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; } = "";
        public string ActionType { get; set; } = ""; // Login, Logout, CreateLesson, SubmitTest, etc.
        public string Description { get; set; } = "";
        public DateTime Timestamp { get; set; } = DateTime.Now;
        public string? AdditionalData { get; set; } // JSON для дополнительных данных
    }
}

