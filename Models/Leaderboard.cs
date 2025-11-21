using System.ComponentModel.DataAnnotations;
namespace HealthTrackApi.Models;

public class Leaderboard
{
[Key]
public string City { get; set; } = string.Empty;

    public double AvgHealthScore { get; set; }
    public int Rank { get; set; }
}
