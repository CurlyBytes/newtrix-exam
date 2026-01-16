using Microsoft.EntityFrameworkCore;
using Netwrix.DevOps.Test.Api.Models;

namespace Netwrix.DevOps.Test.Api.Data;

public class NetwrixDevOpsTestDbContext : DbContext
{
    public NetwrixDevOpsTestDbContext(DbContextOptions<NetwrixDevOpsTestDbContext> options) : base(options)
    {
    }

    public DbSet<Product> Products => Set<Product>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Product>(entity =>
        {
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Name).IsRequired().HasMaxLength(200);
            entity.Property(e => e.Description).HasMaxLength(1000);
            entity.Property(e => e.Price).HasColumnType("decimal(18,2)");
            entity.Property(e => e.CreatedAt).HasDefaultValueSql("GETUTCDATE()");
        });
    }
}
