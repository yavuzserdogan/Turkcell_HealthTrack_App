using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;
using HealthTrackApi.Models;

[ApiController]
[Route("api/[controller]")]
public class JournalController : ControllerBase
{
    private readonly AppDbContext _context;

    public JournalController(AppDbContext context)
    {
        _context = context;
    }

    // 1. Kullanıcının tüm günlük notları
    [HttpGet("{userId}")]
    public IActionResult GetUserJournals(string userId)
    {
        var entries = _context.Journals
            .Where(j => j.UserId == userId)
            .OrderBy(j => j.Date)
            .ToList();

        return Ok(entries);
    }

    // 2. Belirli tarih için günlük not
    [HttpGet("{userId}/{date}")]
    public IActionResult GetJournalByDate(string userId, DateTime date)
    {
        var entry = _context.Journals
            .FirstOrDefault(j => j.UserId == userId && j.Date.Date == date.Date);

        if (entry == null)
            return NotFound("Bu tarihte günlük not bulunamadı.");

        return Ok(entry);
    }

    // 3. Yeni günlük not ekleme
    [HttpPost]
    public IActionResult AddJournal([FromBody] Journal journal)
    {
        if (journal == null)
            return BadRequest("Geçersiz veri.");

        _context.Journals.Add(journal);
        _context.SaveChanges();

        return Ok(journal);
    }
}
