namespace LangScan.Domain.Exceptions.Reasons;

public class TooManyResources() : AbortException(
    status: HttpStatus.CONFLICT,
    detail: "Too many resources are present in the database");
