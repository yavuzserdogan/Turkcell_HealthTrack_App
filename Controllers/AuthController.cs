using Microsoft.AspNetCore.Mvc;
using HealthTrackApi.Data;
using HealthTrackApi.Models;

namespace HealthTrackApi.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly AppDbContext _db;

    public AuthController(AppDbContext db)
    {
        _db = db;
    }

    [HttpPost("register")]
    public IActionResult Register([FromBody] User user)
    {
      
        user.UserId = Guid.NewGuid().ToString();

        _db.Users.Add(user);
        _db.SaveChanges();

        return Ok(new { message = "Kayıt başarılı", user });
    }

  
    [HttpPost("login")]
public IActionResult Login([FromBody] LoginRequest login)
    {
        var user = _db.Users.FirstOrDefault(x =>
            x.Email == login.Email &&
            x.PasswordHash == login.PasswordHash
        );

        if (user == null)
            return Unauthorized(new { error = "Email veya şifre yanlış" });

        return Ok(user);
    }
}
