using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;
using HealthTrackApi.Models;

[ApiController]
[Route("api/[controller]")]
public class DailyLogsController : ControllerBase
{
    private readonly AppDbContext _context;

    public DailyLogsController(AppDbContext context)
    {
        _context = context;
    }

    // 1) Kullanıcının tüm logları (HealthScore hesaplanmaz)
    [HttpGet("{userId}")]
    public IActionResult GetAllLogs(string userId)
    {
        var logs = _context.DailyLogs
            .Where(x => x.UserId == userId)
            .ToList();

        return Ok(logs);
    }

    // 2) Kullanıcının belirli bir tarihteki log'u (HealthScore hesaplanmaz)
    [HttpGet("{userId}/{date}")]
    public IActionResult GetLogByDate(string userId, DateTime date)
    {
        var log = _context.DailyLogs
            .FirstOrDefault(x => x.UserId == userId &&  x.Date.Date == date.Date); 

        if (log == null)
            return NotFound("Günlük kayıt bulunamadı.");

        return Ok(log);
    }
}
