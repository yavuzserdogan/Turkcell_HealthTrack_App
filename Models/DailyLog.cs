using System.ComponentModel.DataAnnotations;

namespace HealthTrackApi.Models;

public class DailyLog
{
    [Key]
    public string LogId { get; set; } = Guid.NewGuid().ToString();

    [Required]
    public string UserId { get; set; } = string.Empty;

    [Required]
    public DateTime Date { get; set; }

    public int Steps { get; set; }
    public int Calories { get; set; }
    public double SleepHours { get; set; }
    public int WaterMl { get; set; }
    public int ScreenTimeMin { get; set; }
    public double HealthScore { get; set; }
}
