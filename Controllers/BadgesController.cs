using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;
using HealthTrackApi.Models;

[ApiController]
[Route("api/[controller]")]
public class BadgesController : ControllerBase
{
    private readonly AppDbContext _context;

    public BadgesController(AppDbContext context)
    {
        _context = context;
    }

    // KULLANICININ TÜM ROZETLERİ
    [HttpGet("{userId}")]
    public IActionResult GetUserBadges(string userId)
    {
        var badges = _context.Badges
            .Where(b => b.UserId == userId)
            .OrderBy(b => b.AwardedAt)
            .ToList();

        return Ok(badges);
    }
}
