using Microsoft.AspNetCore.WebUtilities;
using Swashbuckle.AspNetCore.Annotations;
using System.Net;

namespace LangScan.Infrastructure.Socket.Other;

public class ReturnsAttribute(HttpStatusCode statusCode, string? description = null)
    : SwaggerResponseAttribute((int)statusCode, description ?? ReasonPhrases.GetReasonPhrase((int)statusCode));

public class ReturnsAttribute<T>(HttpStatusCode statusCode, string? description = null)
    : SwaggerResponseAttribute((int)statusCode, description ?? ReasonPhrases.GetReasonPhrase((int)statusCode), typeof(T));
