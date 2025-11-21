
using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;

[ApiController]
[Route("api/[controller]")]
public class LeaderboardController : ControllerBase
{
    private readonly AppDbContext _context;

    public LeaderboardController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public IActionResult GetLeaderboard()
    {
        var cities = _context.Leaderboard
            .OrderBy(x => x.Rank)
            .ToList();

        return Ok(cities);
    }
}
