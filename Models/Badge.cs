using System.ComponentModel.DataAnnotations;
namespace HealthTrackApi.Models;

public class Badge
{
[Key]
public string BadgeId { get; set; } = Guid.NewGuid().ToString();

    public string UserId { get; set; }
    public string Name { get; set; }
    public DateTime AwardedAt { get; set; }
}
