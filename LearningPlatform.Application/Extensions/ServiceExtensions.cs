using Microsoft.Extensions.DependencyInjection;

namespace LearningPlatform.Application.Extensions;

public static class ServiceExtensions
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        return services;
    }
}
