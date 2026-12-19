using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;

namespace LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;

public record PhraseHierarchyDto : IValidatableObject
{
    public required PhraseGroupDto PhraseGroup { get; init; }
    public required IEnumerable<PhraseDto> Phrases
    {
        get;
        // Null is kept as is, so model validation reports it (400) instead of throwing here
        init => field = value is null ? null! : [.. value];
    }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (Phrases?.Any(p => p is null) == true)
            yield return new ValidationResult("Phrases cannot contain null items", [nameof(Phrases)]);
    }
}
