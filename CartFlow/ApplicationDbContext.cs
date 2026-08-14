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

            modelBuilder.Entity<EnumGroupTypeModel>().HasData(
                new EnumGroupTypeModel
                {
                    EnumGroupTypeId = 1,
                    EnumGroupTypeName = "UserType"
                }
            );

            modelBuilder.Entity<EnumTypeModel>().HasData(
                new EnumTypeModel
                {
                    EnumTypeId = (long)PredefinedUserTypes.Admin,
                    EnumGroupTypeId = 1,
                    EnumTypeName = "Admin",
                    Description = "Full system access"
                },
                new EnumTypeModel
                {
                    EnumTypeId = (long)PredefinedUserTypes.Customer,
                    EnumGroupTypeId = 1,
                    EnumTypeName = "Customer",
                    Description = "Default user type"
                },
                new EnumTypeModel
                {
                    EnumTypeId = (long)PredefinedUserTypes.Vendor,
                    EnumGroupTypeId = 1,
                    EnumTypeName = "Vendor",
                    Description = "Can list and sell products"
                }
            );
        }
    }
}