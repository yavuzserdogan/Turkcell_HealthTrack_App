using System.ComponentModel.DataAnnotations;
namespace HealthTrackApi.Models;

public class Recommendation
{
[Key]
public string RecId { get; set; } = Guid.NewGuid().ToString();

    public string UserId { get; set; }
    public string Message { get; set; }
    public string Category { get; set; }
    public int ImpactScore { get; set; }
}
