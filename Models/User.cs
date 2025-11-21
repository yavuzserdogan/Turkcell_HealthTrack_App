using System.ComponentModel.DataAnnotations;
namespace HealthTrackApi.Models;

public class User
{
public string UserId { get; set; } = Guid.NewGuid().ToString();
    public string Name { get; set; }
    public string Surname { get; set; }
    public string Email { get; set; }
    public int Age { get; set; }
    public string Gender { get; set; }
    public string City { get; set; }
    public string ActivityLevel { get; set; }
    public string PasswordHash { get; set; }
}
