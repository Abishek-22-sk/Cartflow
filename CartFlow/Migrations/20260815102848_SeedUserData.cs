using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace CartFlow.Migrations
{
    /// <inheritdoc />
    public partial class SeedUserData : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "User",
                columns: new[] { "UserId", "CreatedDate", "Email", "FirstName", "IsActive", "IsDeleted", "LastName", "PassWord", "PhoneNumber", "PredefinedUserTypeId" },
                values: new object[] { 1L, new DateTime(2025, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "admin@cartflow.com", "Super", true, false, "Admin", "AQAAAAIAAYagAAAAEI/WYSDceK790r1g7ceyRMvo1NMC5CE34VmLUXsY5XVT7iOi92SLT5ls2cREFWhxBQ==", "9655858686", 1L });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "User",
                keyColumn: "UserId",
                keyValue: 1L);
        }
    }
}
