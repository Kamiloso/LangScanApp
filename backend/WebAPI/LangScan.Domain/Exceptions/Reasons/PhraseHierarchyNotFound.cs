namespace LangScan.Domain.Exceptions.Reasons;

public class PhraseHierarchyNotFound() : AbortException(
    status: HttpStatus.NOT_FOUND,
    detail: "Phrase group or phrase does not exist or belongs to another user");
