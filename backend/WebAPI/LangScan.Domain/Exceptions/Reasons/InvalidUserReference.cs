namespace LangScan.Domain.Exceptions.Reasons;

public class InvalidUserReference() : AbortException(
    status: HttpStatus.BAD_REQUEST,
    detail: "The user reference in the request does not match the authenticated user");
