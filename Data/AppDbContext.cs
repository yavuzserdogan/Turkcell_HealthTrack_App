using Microsoft.EntityFrameworkCore;
using HealthTrackApi.Models;

namespace HealthTrackApi.Data;

public class AppDbContext : DbContext
{
    public DbSet<User> Users { get; set; }
    public DbSet<DailyLog> DailyLogs { get; set; }
    public DbSet<Journal> Journals { get; set; }
    public DbSet<Badge> Badges { get; set; }
    public DbSet<Leaderboard> Leaderboard { get; set; }
    public DbSet<Recommendation> Recommendations { get; set; }

    protected override void OnConfiguring(DbContextOptionsBuilder options)
        => options.UseSqlite("Data Source=database.db");

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<DailyLog>()
            .HasOne<User>()
            .WithMany()
            .HasForeignKey(d => d.UserId);

        modelBuilder.Entity<Journal>()
            .HasOne<User>()
            .WithMany()
            .HasForeignKey(j => j.UserId);

        modelBuilder.Entity<Badge>()
            .HasOne<User>()
            .WithMany()
            .HasForeignKey(b => b.UserId);

        modelBuilder.Entity<Recommendation>()
            .HasOne<User>()
            .WithMany()
            .HasForeignKey(r => r.UserId);
    }
}
