using System.ComponentModel.DataAnnotations;

namespace HealthTrackApi.Models;

public class Journal
{
    [Key]
    public string EntryId { get; set; } = Guid.NewGuid().ToString();

    [Required]
    public string UserId { get; set; } = string.Empty;

    [Required]
    public DateTime Date { get; set; }

    [Required]
    public string Note { get; set; } = string.Empty;

    [Required]
    public string Mood { get; set; } = string.Empty;
}

