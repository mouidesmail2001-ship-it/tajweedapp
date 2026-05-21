using LearningPlatform.Application.DTOs.Auth;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using Microsoft.AspNetCore.Identity;
using System.Net.Mail;

namespace LearningPlatform.Application.Services;

public class AuthService : IAuthService
{
    private readonly UserManager<User> _userManager;
    private readonly SignInManager<User> _signInManager;
    private readonly ITokenService _tokenService;

    public AuthService(UserManager<User> userManager,
        SignInManager<User> signInManager,
        ITokenService tokenService)
    {
        _userManager = userManager;
        _signInManager = signInManager;
        _tokenService = tokenService;
    }

    public async Task<AuthResponse> RegisterAsync(RegisterRequest request)
    {
        try
        {
            var _ = new MailAddress(request.Email);
        }
        catch
        {
            throw new InvalidOperationException("Invalid email format");
        }
        var user = new User
        {
            FirstName = request.FirstName,
            LastName = request.LastName,
            Email = request.Email,
            UserName = request.Email
        };

        var result = await _userManager.CreateAsync(user, request.Password);
        if (!result.Succeeded)
        {
            throw new InvalidOperationException(string.Join(" | ", result.Errors.Select(e => e.Description)));
        }

        var role = request.Email.Equals("admin@gmail.com", StringComparison.OrdinalIgnoreCase) ? "Admin" : "Student";
        await _userManager.AddToRoleAsync(user, role);
        var roles = await _userManager.GetRolesAsync(user);

        // تصحيح تلقائي لرتبة الآدمن الرئيسي عند تسجيل الدخول
        if (request.Email.Equals("admin@gmail.com", StringComparison.OrdinalIgnoreCase) && !roles.Contains("Admin"))
        {
            await _userManager.AddToRoleAsync(user, "Admin");
            roles = await _userManager.GetRolesAsync(user);
        }

        var token = _tokenService.GenerateToken(user, roles);

        return new AuthResponse
        {
            Id = user.Id,
            FirstName = user.FirstName,
            LastName = user.LastName,
            Email = user.Email!,
            Role = roles.FirstOrDefault() ?? role,
            Token = token,
            TokenExpiry = DateTime.UtcNow.AddHours(3)
        };
    }

    public async Task<AuthResponse> LoginAsync(LoginRequest request)
    {
        var user = await _userManager.FindByEmailAsync(request.Email);
        if (user == null || !await _userManager.CheckPasswordAsync(user, request.Password))
            throw new UnauthorizedAccessException("Invalid credentials");

        if (!user.IsActive)
            throw new UnauthorizedAccessException("Account is disabled");

        var roles = await _userManager.GetRolesAsync(user);

        // فرض رتبة الآدمن لهذا الإيميل عند تسجيل الدخول لضمان الصلاحية
        if (request.Email.Equals("admin@gmail.com", StringComparison.OrdinalIgnoreCase) && !roles.Contains("Admin"))
        {
            await _userManager.AddToRoleAsync(user, "Admin");
            roles = await _userManager.GetRolesAsync(user);
        }

        var token = _tokenService.GenerateToken(user, roles);
        var finalRole = roles.Contains("Admin") ? "Admin" : (roles.FirstOrDefault() ?? "Student");

        return new AuthResponse
        {
            Id = user.Id,
            FirstName = user.FirstName,
            LastName = user.LastName,
            Email = user.Email!,
            Role = finalRole,
            Token = token,
            TokenExpiry = DateTime.UtcNow.AddHours(3)
        };
    }
}
