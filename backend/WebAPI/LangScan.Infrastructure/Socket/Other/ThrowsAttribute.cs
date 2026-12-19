using LangScan.Domain.Exceptions;
using System;

namespace LangScan.Infrastructure.Socket.Other;

[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
public sealed class ThrowsAttribute<T> : Attribute, IThrowsMetadata
    where T : AbortException, new()
{
    public AbortException Sample { get; } = new T();
}

public interface IThrowsMetadata
{
    AbortException Sample { get; }
}
