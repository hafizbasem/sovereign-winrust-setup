@{
    IncludeDefaultRules = $true
    Severity = @('Error', 'Warning')
    ExcludeRule = @(
        'PSAvoidUsingWriteHost',
        'PSUseShouldProcessForStateChangingFunctions',
        'PSAvoidUsingEmptyCatchBlock',
        'PSUseBOMForUnicodeEncodedFile'
    )
}
