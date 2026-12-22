using System.Data.Common;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;

namespace ProductCatalog.Api.Infrastructure;

public sealed class DatabaseExceptionHandler : IExceptionHandler
{
    private readonly ILogger<DatabaseExceptionHandler> logger;

    public DatabaseExceptionHandler(ILogger<DatabaseExceptionHandler> logger)
    {
        this.logger = logger;
    }

    public async ValueTask<bool> TryHandleAsync(
        HttpContext httpContext,
        Exception exception,
        CancellationToken cancellationToken)
    {
        if (exception is DbUpdateException or DbException or RetryLimitExceededException or TimeoutException)
        {
            logger.LogError(exception, "A database availability or operation failure occurred.");

            httpContext.Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
            await httpContext.Response.WriteAsJsonAsync(new
            {
                status = "error",
                title = "Database unavailable",
                statusCode = StatusCodes.Status503ServiceUnavailable
            }, cancellationToken);
            return true;
        }

        logger.LogError(exception, "An unexpected server error occurred.");

        httpContext.Response.StatusCode = StatusCodes.Status500InternalServerError;
        await httpContext.Response.WriteAsJsonAsync(new
        {
            status = "error",
            title = "An unexpected server error occurred.",
            statusCode = StatusCodes.Status500InternalServerError
        }, cancellationToken);
        return true;
    }
}
