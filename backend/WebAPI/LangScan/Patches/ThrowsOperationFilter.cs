using LangScan.Domain.Exceptions;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Infrastructure.Socket.Other;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;
using System.Collections.Generic;
using System.Linq;

namespace LangScan.Patches;

public class ThrowsOperationFilter : IOperationFilter
{
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        IEnumerable<AbortException> errors = context.ApiDescription.ActionDescriptor.EndpointMetadata
            .OfType<IThrowsMetadata>()
            .Select(m => m.Sample);

        // Model binding / validation can reject any endpoint that accepts input
        if (context.ApiDescription.ParameterDescriptions.Count > 0)
            errors = errors.Append(new InvalidRequest());

        var byStatus = errors
            .DistinctBy(e => e.GetType())
            .GroupBy(e => e.Status)
            .OrderBy(g => g.Key)
            .ToList();

        if (byStatus.Count == 0)
            return;

        var schema = context.SchemaGenerator.GenerateSchema(typeof(ProblemDto), context.SchemaRepository);
        operation.Responses ??= [];

        foreach (var group in byStatus)
        {
            operation.Responses[group.Key.ToString()] = new OpenApiResponse
            {
                Description = string.Join(" | ", group.Select(e => e.Detail)),
                Content = new Dictionary<string, OpenApiMediaType>
                {
                    ["application/json"] = new() { Schema = schema }
                }
            };
        }
    }
}
