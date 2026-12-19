using LangScan.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace LangScan.Migrations
{
    [DbContext(typeof(AppDbContext))]
    [Migration("20261219120000_NormalizeUserEmails")]
    public partial class NormalizeUserEmails : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Fails on the unique index if two accounts differ only by letter case: merge them manually first
            migrationBuilder.Sql("""UPDATE users SET "Email" = lower(btrim("Email")) WHERE "Email" <> lower(btrim("Email"));""");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Original letter case is not recoverable
        }
    }
}
