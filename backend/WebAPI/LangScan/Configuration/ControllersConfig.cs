using LangScan.Domain.Exceptions;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Infrastructure.Socket.Other;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using System.Linq;

namespace LangScan.Configuration;

public static class ControllersConfig
{
    public static IServiceCollection AddControllersWithOptions(this IServiceCollection services, IHostEnvironment environment)
    {
        bool strictContract = environment.IsDevelopment() || environment.IsTesting();
        services.AddSingleton(new ErrorContractOptions(FailOnUndeclared: strictContract));

        services.AddControllers(options => options.Filters.Add(new ProducesAttribute("application/json")))
            .ConfigureApiBehaviorOptions(options =>
            {
                options.InvalidModelStateResponseFactory = context =>
                {
                    string detail = string.Join("; ", context.ModelState
                        .Where(kvp => kvp.Value?.Errors.Count > 0)
                        .Select(kvp => $"{(kvp.Key is "" ? "body" : kvp.Key)}: " +
                            string.Join(", ", kvp.Value!.Errors.Select(e => e.ErrorMessage))));

                    AbortException error = new InvalidRequest(detail);
                    return new ObjectResult(ProblemDto.Of(error)) { StatusCode = error.Status };
                };
            });

        return services;
    }
}
