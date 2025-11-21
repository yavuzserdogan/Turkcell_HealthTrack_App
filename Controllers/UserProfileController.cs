using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;

[ApiController]
[Route("api/[controller]")]
public class UserProfileController : ControllerBase
{
    private readonly AppDbContext _context;

    public UserProfileController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("{userId}")]
    public IActionResult GetProfileStats(string userId)
    {
        var logs = _context.DailyLogs
            .Where(x => x.UserId == userId)
            .ToList();

        if (!logs.Any())
            return NotFound("Kullanıcının günlük verisi bulunamadı.");

        var result = new
        {
            UserId = userId,
            AvgSleepHours = Math.Round(logs.Average(x => x.SleepHours), 2),
            AvgSteps = Math.Round(logs.Average(x => x.Steps), 0),
            AvgScreenTime = Math.Round(logs.Average(x => x.ScreenTimeMin), 0),
            AvgWater = Math.Round(logs.Average(x => x.WaterMl), 0),
            AvgHealthScore = Math.Round(logs.Average(x => x.HealthScore), 2)
        };

        return Ok(result);
    }
}
