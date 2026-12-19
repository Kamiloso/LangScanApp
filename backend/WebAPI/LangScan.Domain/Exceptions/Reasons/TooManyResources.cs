namespace LangScan.Domain.Exceptions.Reasons;

public class TooManyResources() : AbortException(
    status: HttpStatus.CONFLICT,
    detail: "The limit of stored resources has been reached");
