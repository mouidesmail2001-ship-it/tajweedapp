using LearningPlatform.Application.DTOs.Auth;
using LearningPlatform.Domain.Entities;

namespace LearningPlatform.Application.Interfaces.Services;

public interface ITokenService
{
    string GenerateToken(User user, IEnumerable<string> roles);
}
