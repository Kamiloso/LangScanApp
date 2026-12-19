using LangScan.Patches;
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.OpenApi;

namespace LangScan.Configuration;

public static class SwaggerConfig
{
    public static IServiceCollection AddSwaggerGenWithOptions(this IServiceCollection services)
    {
        services.AddSwaggerGen(options =>
        {
            options.SupportNonNullableReferenceTypes();
            options.SchemaFilter<ValidationSchemaFilter>();
            options.OperationFilter<ThrowsOperationFilter>();
            options.EnableAnnotations();

            options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
            {
                Name = "Authorization",
                Type = SecuritySchemeType.Http,
                Scheme = "Bearer",
                BearerFormat = "JWT",
                In = ParameterLocation.Header
            });

            options.AddSecurityRequirement(document => new OpenApiSecurityRequirement
            {
                [new OpenApiSecuritySchemeReference("Bearer", document)] = []
            });
        });

        return services;
    }

    public static WebApplication SetupSwagger(this WebApplication app)
    {
        // The app is open source anyway, so we'll expose this.

        app.UseSwagger();
        app.UseSwaggerUI();

        return app;
    }
}
