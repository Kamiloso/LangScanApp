using LangScan.Domain.Exceptions;
using LangScan.Infrastructure.Socket.Other;
using LangScan.Infrastructure.Technology;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace LangScan.Infrastructure.Socket.Extensions;

public abstract class ControllerExtension(IRequestRetrySystem retry) : ControllerBase
{
    protected async Task<ActionResult<T>> Run<T>(
        Func<Task<T>> executor,
        Func<T, ActionResult<T>>? success = null)
    {
        success ??= x => Ok(x);

        try
        {
            T data = await retry.RetryOnError(executor);
            return success(data);
        }
        catch (AbortException ex)
        {
            EnsureDeclared(ex);
            return StatusCode(ex.Status, ProblemDto.Of(ex));
        }
    }

    protected async Task<ActionResult> Run(
        Func<Task> executor,
        Func<ActionResult>? success = null)
    {
        success ??= () => Ok();

        ActionResult<int> response = await Run(
            executor: async () =>
            {
                await executor();
                return 0;
            },
            success: _ => success()
        );

        return response.Result!;
    }

    private void EnsureDeclared(AbortException ex)
    {
        bool isDeclared = HttpContext.GetEndpoint()?.Metadata
            .GetOrderedMetadata<IThrowsMetadata>()
            .Any(m => m.Sample.GetType() == ex.GetType()) ?? true;

        if (isDeclared)
            return;

        string endpoint = HttpContext.GetEndpoint()?.DisplayName ?? "unknown endpoint";
        string message = $"'{ex.GetType().Name}' is not declared with [Throws<{ex.GetType().Name}>] on {endpoint}";

        HttpContext.RequestServices.GetRequiredService<ILogger<ControllerExtension>>()
            .LogError("Undocumented error response: {Message}", message);

        if (HttpContext.RequestServices.GetService<ErrorContractOptions>()?.FailOnUndeclared == true)
            throw new InvalidOperationException(message, ex);
    }
}
