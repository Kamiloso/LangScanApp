namespace LangScan.Domain.Exceptions.Reasons;

public class InvalidRequest(string detail) : AbortException(
    status: HttpStatus.BAD_REQUEST,
    detail: detail)
{
    public InvalidRequest() : this("The request is malformed or fails validation") { }
}
