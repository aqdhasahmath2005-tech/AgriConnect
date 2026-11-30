using AgriConnect.Shared;
using Microsoft.EntityFrameworkCore;

namespace AgriConnect.Farmer.Api.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<SupplyRequest> Requests => Set<SupplyRequest>();
    public DbSet<Crop> Crops => Set<Crop>();
    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<SupplyRequest>().Property(x=>x.Total).HasPrecision(18,2);
        b.Entity<SupplyRequest>().Property(x=>x.Status).IsConcurrencyToken();
        b.Entity<SupplyRequest>().Property(x=>x.AssignedOfficer).IsConcurrencyToken();
        b.Entity<SupplyRequest>().Property(x=>x.DeliveryStatus).IsConcurrencyToken();
        b.Entity<Crop>().Property(x=>x.Price).HasPrecision(18,2);
    }
}
