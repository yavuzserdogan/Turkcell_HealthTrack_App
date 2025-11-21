using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;
using HealthTrackApi.Models;

[ApiController]
[Route("api/[controller]")]
public class RecommendationsController : ControllerBase
{
    private readonly AppDbContext _context;

    public RecommendationsController(AppDbContext context)
    {
        _context = context;
    }

    // Kullanıcının önerilerini getir
    [HttpGet("{userId}")]
    public IActionResult GetUserRecommendations(string userId)
    {
        var recs = _context.Recommendations
            .Where(r => r.UserId == userId)
            .ToList();

        return Ok(recs);
    }
}
