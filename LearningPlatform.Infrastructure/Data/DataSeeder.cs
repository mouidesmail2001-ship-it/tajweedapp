using System;
using LearningPlatform.Domain.Entities;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Data;

public static class DataSeeder
{
    public static async Task SeedAsync(
        ApplicationDbContext context,
        UserManager<User> userManager,
        RoleManager<IdentityRole> roleManager)
    {
        var envName = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") ?? "";
        var isDev = envName.Equals("Development", StringComparison.OrdinalIgnoreCase);
        try
        {
            var pending = await context.Database.GetPendingMigrationsAsync();
            if (pending != null && pending.Any())
            {
                await context.Database.MigrateAsync();
            }
        }
        catch (Exception ex)
        {
            if (isDev)
            {
                Console.WriteLine("DB migration failed: " + ex.Message);
            }
            else
            {
                throw;
            }
        }

        var disableDefaultStudent = (Environment.GetEnvironmentVariable("DISABLE_DEFAULT_STUDENT") ?? "")
            .Equals("true", StringComparison.OrdinalIgnoreCase) || isDev;

        var roles = new[] { "Admin", "Student" };
        foreach (var role in roles)
        {
            if (!await roleManager.RoleExistsAsync(role))
            {
                await roleManager.CreateAsync(new IdentityRole(role));
            }
        }

        // ضمان وجود الأدمن الرئيسي دائماً وبشكل مستقل
        var mainAdminEmail = "admin@gmail.com";
        var mainAdmin = await userManager.FindByEmailAsync(mainAdminEmail);
        if (mainAdmin == null)
        {
            mainAdmin = new User
            {
                FirstName = "System",
                LastName = "Admin",
                Email = mainAdminEmail,
                UserName = mainAdminEmail,
                EmailConfirmed = true,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };
            await userManager.CreateAsync(mainAdmin, "Admin@123");
        }
        
        if (!await userManager.IsInRoleAsync(mainAdmin, "Admin"))
        {
            await userManager.AddToRoleAsync(mainAdmin, "Admin");
        }

        var admins = await userManager.GetUsersInRoleAsync("Admin");
        if (admins == null || admins.Count == 0)
        {
            var enableDefaultAdmin = (Environment.GetEnvironmentVariable("ENABLE_DEFAULT_ADMIN") ?? "")
                .Equals("true", StringComparison.OrdinalIgnoreCase) || isDev;
            var adminEmail = Environment.GetEnvironmentVariable("DEFAULT_ADMIN_EMAIL") ?? "admin@gmail.com";
            var adminPassword = Environment.GetEnvironmentVariable("DEFAULT_ADMIN_PASSWORD") ?? "Admin@123";
            var legacyAdmin = await context.Users
                .FirstOrDefaultAsync(u => ((u.Email ?? "").Replace(" ", "")).Equals(adminEmail, StringComparison.OrdinalIgnoreCase));
            if (legacyAdmin != null)
            {
                legacyAdmin.Email = adminEmail;
                legacyAdmin.UserName = adminEmail;
                legacyAdmin.NormalizedEmail = adminEmail.ToUpperInvariant();
                legacyAdmin.NormalizedUserName = adminEmail.ToUpperInvariant();
                legacyAdmin.EmailConfirmed = true;
                legacyAdmin.IsActive = true;
                await context.SaveChangesAsync();
                if (legacyAdmin.Email.EndsWith("@gmail.com", StringComparison.OrdinalIgnoreCase))
                {
                    if (!await userManager.IsInRoleAsync(legacyAdmin, "Admin"))
                    {
                        await userManager.AddToRoleAsync(legacyAdmin, "Admin");
                    }
                }
            }
            else if (enableDefaultAdmin && adminEmail.EndsWith("@gmail.com", StringComparison.OrdinalIgnoreCase))
            {
                var admin = new User
                {
                    FirstName = "System",
                    LastName = "Admin",
                    Email = adminEmail,
                    UserName = adminEmail,
                    EmailConfirmed = true,
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow
                };
                var createResult = await userManager.CreateAsync(admin, adminPassword);
                if (createResult.Succeeded)
                {
                    await userManager.AddToRoleAsync(admin, "Admin");
                }
            }
        }

        if (!disableDefaultStudent)
        {
            var studentEmail = Environment.GetEnvironmentVariable("DEFAULT_STUDENT_EMAIL") ?? "student@gmail.com";
            var studentPassword = Environment.GetEnvironmentVariable("DEFAULT_STUDENT_PASSWORD") ?? "Student@123";
            var student = await userManager.FindByEmailAsync(studentEmail);
            if (student == null)
            {
                // Try to repair legacy student with whitespace issues
                var legacyStudent = await context.Users
                    .FirstOrDefaultAsync(u => (u.Email ?? "").Replace(" ", "") == studentEmail);
                if (legacyStudent != null)
                {
                    legacyStudent.Email = studentEmail;
                    legacyStudent.UserName = studentEmail;
                    legacyStudent.NormalizedEmail = studentEmail.ToUpperInvariant();
                    legacyStudent.NormalizedUserName = studentEmail.ToUpperInvariant();
                    legacyStudent.EmailConfirmed = true;
                    legacyStudent.IsActive = true;
                    await context.SaveChangesAsync();
                    if (!await userManager.IsInRoleAsync(legacyStudent, "Student"))
                    {
                        await userManager.AddToRoleAsync(legacyStudent, "Student");
                    }
                }
                else
                {
                    student = new User
                    {
                        FirstName = "Default",
                        LastName = "Student",
                        Email = studentEmail,
                        UserName = studentEmail,
                        EmailConfirmed = true,
                        IsActive = true,
                        CreatedAt = DateTime.UtcNow
                    };

                    var studentCreate = await userManager.CreateAsync(student, studentPassword);
                    if (studentCreate.Succeeded)
                    {
                        await userManager.AddToRoleAsync(student, "Student");
                    }
                }
            }
            else
            {
                if (!await userManager.IsInRoleAsync(student, "Student"))
                {
                    await userManager.AddToRoleAsync(student, "Student");
                }
            }
        }
        else
        {
            var studentEmail = Environment.GetEnvironmentVariable("DEFAULT_STUDENT_EMAIL") ?? "student@gmail.com";
            var student = await userManager.FindByEmailAsync(studentEmail)
                ?? await context.Users.FirstOrDefaultAsync(u => (u.Email ?? "").Replace(" ", "") == studentEmail);
            if (student != null)
            {
                var studentRoles = await userManager.GetRolesAsync(student);
                foreach (var r in studentRoles)
                {
                    await userManager.RemoveFromRoleAsync(student, r);
                }
                await userManager.DeleteAsync(student);
            }
        }
    }
}
