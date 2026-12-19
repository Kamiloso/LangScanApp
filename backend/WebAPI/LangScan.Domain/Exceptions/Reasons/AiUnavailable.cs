namespace LangScan.Domain.Exceptions.Reasons;

public class AiUnavailable() : AbortException(
    status: HttpStatus.SERVICE_UNAVAILABLE,
    detail: "None of the AI providers returned a usable response");
