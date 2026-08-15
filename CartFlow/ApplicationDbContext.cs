// ApplicationDbContext.cs
using CartFlow.Enums;
using CartFlow.Model;
using Microsoft.EntityFrameworkCore;

namespace CartFlow
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options) { }

        public DbSet<UserModel> User { get; set; }

        public DbSet<ProductModel> Product { get; set; }

        public DbSet<CategoryModel> Category { get; set; }
        public DbSet<EnumGroupTypeModel> EnumGroupType { get; set; }
        public DbSet<EnumTypeModel> EnumType { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            modelBuilder.Entity<EnumTypeModel>().HasOne(e => e.EnumGroupType)
                .WithMany(g => g.EnumTypes)
                .HasForeignKey(e => e.EnumGroupTypeId);

            modelBuilder.Entity<EnumTypeModel>()
                .Property(e => e.EnumTypeId)
                .ValueGeneratedNever();
            modelBuilder.Entity<EnumGroupTypeModel>().HasData(Mig_Data.GetEnumGroupTypes());
            modelBuilder.Entity<EnumTypeModel>().HasData(Mig_Data.GetEnumTypes());
            modelBuilder.Entity<UserModel>().HasData(Mig_Data.GetUsers());
        }
    }
}
