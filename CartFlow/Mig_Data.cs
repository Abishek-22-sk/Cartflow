using CartFlow.Enums;
using CartFlow.Model;

namespace CartFlow
{
    public class Mig_Data
    {
            private static readonly DateTime SeedDate = new DateTime(2025, 1, 1, 0, 0, 0, DateTimeKind.Utc);

        public static EnumGroupTypeModel[] GetEnumGroupTypes() => new[]
            {
                new EnumGroupTypeModel
                {
                    EnumGroupTypeId = 1,
                    EnumGroupTypeName = "UserType"
                }
            };

            public static EnumTypeModel[] GetEnumTypes() => new[]
            {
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
            };

            public static UserModel[] GetUsers() => new[]
            {
                new UserModel
                {
                    UserId = 1,
                    FirstName = "Super",
                    LastName = "Admin",
                    Email = "admin@cartflow.com",
                    PhoneNumber = "9655858686",
                    PassWord = "AQAAAAIAAYagAAAAEI/WYSDceK790r1g7ceyRMvo1NMC5CE34VmLUXsY5XVT7iOi92SLT5ls2cREFWhxBQ==",
                    PredefinedUserTypeId = (long)PredefinedUserTypes.Admin,
                    IsActive = true,
                    IsDeleted = false,
                    CreatedDate = SeedDate
                },
        };
    }
   
}
