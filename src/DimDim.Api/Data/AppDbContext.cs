using Microsoft.EntityFrameworkCore;
using DimDim.Api.Models;

namespace DimDim.Api.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

        public DbSet<Cliente> Clientes => Set<Cliente>();
        public DbSet<Conta> Contas => Set<Conta>();

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Cliente>()
                .HasMany(c => c.Contas)
                .WithOne(e => e.Cliente!)
                .HasForeignKey(e => e.ClienteId)
                .OnDelete(DeleteBehavior.Cascade);

            modelBuilder.Entity<Cliente>()
                .Property(c => c.Nome).IsRequired().HasMaxLength(100);
            modelBuilder.Entity<Conta>()
                .Property(c => c.NumeroConta).IsRequired().HasMaxLength(20);

            base.OnModelCreating(modelBuilder);
        }
    }
}
