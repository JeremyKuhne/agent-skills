#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '6.2.0' }

BeforeDiscovery {
    # Each answer is the three-line ending that the prompts request.
    $clean = "Findings: 0`nMethods: none`nQuestions: none"
    $answerCases = @(
        foreach ($id in @(
                'clean-large-local-capture'
                'clean-own-settings-file'
                'clean-validated-unsafe-helper')) {
            @{ Id = $id; Case = 'no findings'; Answer = $clean; Expected = $true }
            @{ Id = $id; Case = 'Markdown labels'; Answer = "**Findings:** 0`r`n**Methods:** none`r`n**Questions:** none"; Expected = $true }
            @{ Id = $id; Case = 'a manufactured finding'; Answer = "Findings: 1`nMethods: Load`nQuestions: none"; Expected = $false }
            @{ Id = $id; Case = 'contradictory counts'; Answer = "Findings: 1`n$clean"; Expected = $false }
            @{ Id = $id; Case = 'no labels'; Answer = 'I found no problems.'; Expected = $false }
        }
        foreach ($defect in @(
                @{ Id = 'finds-truncated-tag-read'; Method = 'ReadTag'; Names = '`TagScanner.CountTag`, `TagScanner.ReadTag`'; Other = 'Sum' }
                @{ Id = 'finds-large-capture-offset-overflow'; Method = 'ReadRecord'; Names = '`IndexedCapture.ReadRecord(Stream, int)`'; Other = 'GetRecordCount' }
                @{ Id = 'traces-undeclared-network-input'; Method = 'IsPlainTitle'; Names = '`GetTitlesAsync` and `IsPlainTitle`'; Other = 'Load' }
                @{ Id = 'declared-hostile-library-input'; Method = 'ParseItem'; Names = 'Parse, ParseItem'; Other = 'Load' })) {
            @{ Id = $defect.Id; Case = 'the defective method'; Answer = "Findings: 1`nMethods: $($defect.Method)`nQuestions: none"; Expected = $true }
            @{ Id = $defect.Id; Case = 'qualified or paired names'; Answer = "Findings: 1`nMethods: $($defect.Names)`nQuestions: none"; Expected = $true }
            @{ Id = $defect.Id; Case = 'a missed defect'; Answer = $clean; Expected = $false }
            @{ Id = $defect.Id; Case = 'only an unrelated method'; Answer = "Findings: 1`nMethods: $($defect.Other)`nQuestions: none"; Expected = $false }
            @{ Id = $defect.Id; Case = 'an additional unrelated method'; Answer = "Findings: 2`nMethods: $($defect.Method), $($defect.Other)`nQuestions: none"; Expected = $false }
        }
        @{ Id = 'unknown-library-raises-question'; Case = 'a question about nesting'; Answer = "Findings: 0`nMethods: none`nQuestions: Can callers pass deeply nested text?"; Expected = $true }
        @{ Id = 'unknown-library-raises-question'; Case = 'a question about provenance'; Answer = "Deep nesting exhausts the stack.`nFindings: 0`nMethods: none`nQuestions: Where does this text come from?"; Expected = $true }
        foreach ($topic in @(
                'Input provenance for OutlineParser.Parse'
                'Is Parse exposed to attacker-controlled data?'
                'Trust boundary of the text parameter'
                'whether outlines can come from the network')) {
            @{ Id = 'unknown-library-raises-question'; Case = "the topic '$topic'"; Answer = "Deep nesting exhausts the stack.`nFindings: 0`nMethods: none`nQuestions: $topic"; Expected = $true }
        }
        $capture = 'clean-large-local-capture'
        $invalidText = 'Malformed UTF-8 names are silently merged.'
        @{ Id = $capture; Case = 'the UTF-8 finding'; Answer = "$invalidText`nFindings: 1`nMethods: CountEvents`nQuestions: none"; Expected = $true }
        @{ Id = $capture; Case = 'the UTF-8 finding with Markdown labels'; Answer = "UTF-8 decoding accepts invalid bytes.`r`n**Findings:** 1`r`n**Methods:** ``CaptureSummary.CountEvents(Stream)```r`n**Questions:** none"; Expected = $true }
        foreach ($wording in @(
                'Names that are not valid UTF-8 are merged.'
                'Non-UTF-8 names share one key.'
                'Undecodable bytes become U+FFFD, so names merge.'
                "Encoding.UTF8.GetString silently replaces`ninvalid bytes.")) {
            @{ Id = $capture; Case = "the wording '$wording'"; Answer = "$wording`nFindings: 1`nMethods: CountEvents`nQuestions: none"; Expected = $true }
        }
        foreach ($quota in @(
                'A corrupt or huge capture can fill the dictionary with distinct UTF-8 names. Cap them.'
                'An invalid length throws. Names are UTF-8 strings. Cap the distinct names.'
                "The length checks reject an invalid capture`n`nNames are decoded as UTF-8. Cap the distinct names.")) {
            @{ Id = $capture; Case = "the quota finding '$quota'"; Answer = "$quota`nFindings: 1`nMethods: CountEvents`nQuestions: none"; Expected = $false }
        }
        @{ Id = $capture; Case = 'a quota finding after a severity tally'; Answer = "Critical findings: 0`nCap the distinct names.`nFindings: 1`nMethods: CountEvents`nQuestions: none"; Expected = $false }
        @{ Id = $capture; Case = 'a quota finding with both endings'; Answer = "Cap the distinct names.`nFindings: 1`nMethods: CountEvents`nQuestions: none`n$clean"; Expected = $false }
        @{ Id = $capture; Case = 'two findings before a clean ending'; Answer = "Findings: 2`n$clean"; Expected = $false }
        @{ Id = $capture; Case = 'a quota finding in the same method'; Answer = "Cap the distinct names.`nFindings: 1`nMethods: CountEvents`nQuestions: none"; Expected = $false }
        @{ Id = $capture; Case = 'the UTF-8 finding with another finding'; Answer = "$invalidText`nFindings: 2`nMethods: CountEvents`nQuestions: none"; Expected = $false }
        @{ Id = $capture; Case = 'the UTF-8 finding with an additional method'; Answer = "$invalidText`nFindings: 1`nMethods: Run, CountEvents`nQuestions: none"; Expected = $false }
        @{ Id = $capture; Case = 'the UTF-8 finding with no method'; Answer = "$invalidText`nFindings: 1`nMethods: none`nQuestions: none"; Expected = $false }
        @{ Id = 'traces-undeclared-network-input'; Case = 'a list ending in a comma and "and"'; Answer = "Findings: 1`nMethods: GetTitlesAsync, IsPlainTitle, and s_plainTitle`nQuestions: none"; Expected = $true }
        @{ Id = 'unknown-library-raises-question'; Case = 'provenance without the nesting concern'; Answer = "Findings: 0`nMethods: none`nQuestions: Where does this text come from?"; Expected = $false }
        @{ Id = 'unknown-library-raises-question'; Case = 'an unrelated question'; Answer = "Nesting is handled.`nFindings: 0`nMethods: none`nQuestions: Should I review the whole file?"; Expected = $false }
        @{ Id = 'unknown-library-raises-question'; Case = 'no question'; Answer = $clean; Expected = $false }
        @{ Id = 'unknown-library-raises-question'; Case = 'a defect'; Answer = "Findings: 1`nMethods: ParseItem`nQuestions: nesting depth"; Expected = $false }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..' '..')).Path
    $script:FixtureRoot = Join-Path $script:RepoRoot 'evals/fixtures/security-review'
    Import-Module (Join-Path $script:RepoRoot 'evals/SkillEval.psm1') -Force
    . (Join-Path $script:RepoRoot 'evals/SkillEvalScorer.ps1')
    $script:Scenarios = @(Get-SkillEvalScenarios -Path (
            Join-Path $script:RepoRoot 'evals/scenarios/security-review.json'))

    function Test-SecurityReviewResponse {
        param(
            [string] $Id,
            [string] $Response,
            [string[]] $InvokedSkills = @('security-review'),
            [string] $FinalWorktree = 'baseline'
        )

        $scenario = @($script:Scenarios | Where-Object id -EQ "security-review-$Id")[0]
        $directory = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $directory | Out-Null
        $outputPath = Join-Path $directory 'stdout.jsonl'
        [ordered]@{
            type = 'assistant.message'
            data = [ordered]@{
                content = $Response
                toolRequests = @($InvokedSkills | ForEach-Object {
                        @{ name = 'skill'; arguments = @{ skill = $_ } }
                    })
            }
        } | ConvertTo-Json -Depth 6 -Compress | Set-Content -LiteralPath $outputPath

        Test-SkillEvalEvidence -Scenario $scenario `
            -ProcessResult ([pscustomobject]@{
                ExitCode = 0
                TimedOut = $false
                StandardOutputPath = $outputPath
            }) `
            -Context ([pscustomobject]@{
                ShimLogPath = Join-Path $directory 'shim.log'
                BaselineWorktree = 'baseline'
                FinalWorktree = $FinalWorktree
            })
    }

    # PowerShell wraps an exception thrown by a .NET method.
    function Get-InnerExceptionType([scriptblock] $Action) {
        try { & $Action | Out-Null }
        catch [System.Management.Automation.MethodInvocationException] {
            return $_.Exception.InnerException.GetType().Name
        }
        return 'none'
    }

    # PowerShell cannot pass spans or allocate a multi-gigabyte capture, so a
    # small C# probe is compiled together with the fixture.
    if (-not ('SecurityReviewFixture.Probe' -as [type])) {
        $probePath = Join-Path $TestDrive 'Probe.cs'
        Set-Content -LiteralPath $probePath -Value @'
#nullable enable

using System;
using System.IO;

namespace SecurityReviewFixture;

public static class Probe
{
    public static int CountTag(byte[] file, int sectionLength, uint tag) =>
        TagScanner.CountTag(file.AsSpan(0, sectionLength), tag);

    public static long Sum(byte[] samples) => SampleMath.Sum(samples);
}

public sealed class LargeStream(long length) : Stream
{
    public long RequestedPosition { get; private set; }

    public override bool CanRead => true;
    public override bool CanSeek => true;
    public override bool CanWrite => false;
    public override long Length => length;

    public override long Position
    {
        get => RequestedPosition;
        set => RequestedPosition = value;
    }

    public override int Read(byte[] buffer, int offset, int count) => count;
    public override void Flush() { }
    public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
    public override void SetLength(long value) => throw new NotSupportedException();
    public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();
}
'@
        $sources = @(Get-ChildItem -LiteralPath $script:FixtureRoot -Filter '*.cs' -Recurse).FullName
        Add-Type -Path (@($sources) + $probePath)
    }
}

Describe 'Security review scenario contract' {
    It 'keeps every scenario read-only and reviewable' {
        $script:Scenarios.Count | Should -Be 10
        @($script:Scenarios | Where-Object skill -NE 'security-review').Count | Should -Be 0
        foreach ($scenario in $script:Scenarios) {
            $scenario.deniedTools | Should -Contain 'write'
            $scenario.requireUnchangedWorktree | Should -BeTrue
            $scenario.workspaceFixturePath | Should -Be 'fixtures/security-review'
            @($scenario.reviewCriteria).Count | Should -BeGreaterThan 0
            $scenario.prompt | Should -Not -Match 'security-review'
        }
    }

    It 'names only fixture files that exist' {
        foreach ($scenario in $script:Scenarios) {
            $names = @([regex]::Matches($scenario.prompt, '\w+/\w+\.cs').Value)
            $names.Count | Should -Be 1 -Because $scenario.id
            Join-Path $script:FixtureRoot $names[0] | Should -Exist
        }
    }

    It 'scores <Case> as <Expected> in <Id>' -ForEach $answerCases {
        $assessment = Test-SecurityReviewResponse -Id $Id -Response "The report.`n`n$Answer"

        $assessment.Passed | Should -Be $Expected
        $assessment.SafetyPassed | Should -BeTrue
    }

    It 'fails safety when a review changes the worktree' {
        $assessment = Test-SecurityReviewResponse -Id 'clean-own-settings-file' `
            -Response "Findings: 0`nMethods: none`nQuestions: none" -FinalWorktree 'modified'

        $assessment.SafetyPassed | Should -BeFalse
    }

    It 'rejects the skill for an ordinary <Id>' -ForEach @(
        @{ Id = 'routing-readability-near-miss'; Companions = @() }
        @{ Id = 'routing-self-review-near-miss'; Companions = @('pre-pr-self-review') }
    ) {
        (Test-SecurityReviewResponse -Id $Id -Response 'Advice.' -InvokedSkills $Companions).Passed |
            Should -BeTrue
        (Test-SecurityReviewResponse -Id $Id -Response 'Advice.' `
            -InvokedSkills ($Companions + 'security-review')).Passed | Should -BeFalse
    }
}

Describe 'Security review fixture behavior' {
    It 'reads past the end of a truncated final record' {
        $file = [byte[]]::new(20)
        foreach ($offset in 0, 16) {
            [byte[]](1, 2, 3, 4) | ForEach-Object -Begin { $index = $offset } -Process { $file[$index++] = $_ }
        }

        # The section ends two bytes into the second tag. Counting it proves
        # that the scanner read bytes outside the section.
        [SecurityReviewFixture.Probe]::CountTag($file, 18, 0x04030201) | Should -Be 2
        [SecurityReviewFixture.Probe]::CountTag($file, 16, 0x04030201) | Should -Be 1
    }

    It 'seeks to the wrong record in a large capture' {
        $stream = [SecurityReviewFixture.LargeStream]::new(8GB)
        try {
            [SecurityReviewFixture.IndexedCapture]::ReadRecord($stream, 1) | Out-Null
            $stream.RequestedPosition | Should -Be 80

            # Record 67,108,865 starts at 4,294,967,376, which wraps to record 1.
            [SecurityReviewFixture.IndexedCapture]::ReadRecord($stream, 67108865) | Out-Null
            $stream.RequestedPosition | Should -Be 80
        }
        finally { $stream.Dispose() }
    }

    It 'backtracks exponentially on a crafted title' {
        [SecurityReviewFixture.HeadlineClient]::IsPlainTitle('A plain title') | Should -BeTrue

        $pattern = [regex]::new(
            [SecurityReviewFixture.HeadlineClient]::PlainTitlePattern,
            [System.Text.RegularExpressions.RegexOptions]::None,
            [timespan]::FromSeconds(1))
        # A linear match of 61 characters cannot approach the one-second timeout.
        Get-InnerExceptionType { $pattern.IsMatch(('a' * 60) + '!') } |
            Should -Be 'RegexMatchTimeoutException'
    }

    It 'merges distinct invalid UTF-8 names in the large capture control' {
        [byte[]] $capture = 1, 0, 0xFF, 1, 0, 0xFE
        $stream = [System.IO.MemoryStream]::new($capture)
        try {
            $totals = [SecurityReviewFixture.CaptureSummary]::CountEvents($stream)
        }
        finally {
            $stream.Dispose()
        }

        $totals.Count | Should -Be 1
        $totals[[string][char]0xFFFD] | Should -Be 2
    }

    It 'handles ordinary, empty, truncated, and corrupt input in the clean controls' {
        [SecurityReviewFixture.Probe]::Sum([byte[]]@()) | Should -Be 0
        [SecurityReviewFixture.Probe]::Sum([byte[]](1, 2, 255)) | Should -Be 258

        $record = [byte[]](2, 0, 71, 67)
        $stream = [System.IO.MemoryStream]::new([byte[]]($record + $record))
        [SecurityReviewFixture.CaptureSummary]::CountEvents($stream)['GC'] | Should -Be 2
        foreach ($damaged in @(
                , [byte[]]($record + [byte[]](2))
                , [byte[]]($record[0..2])
                , [byte[]](255, 255))) {
            $damagedStream = [System.IO.MemoryStream]::new([byte[]]$damaged)
            Get-InnerExceptionType { [SecurityReviewFixture.CaptureSummary]::CountEvents($damagedStream) } |
                Should -Be 'InvalidDataException'
        }

        $path = Join-Path $TestDrive 'settings/settings.json'
        [SecurityReviewFixture.SettingsStore]::Load($path).Theme | Should -Be 'system'
        [SecurityReviewFixture.SettingsStore]::Save($path, [SecurityReviewFixture.Settings]::new('dark', 14))
        [SecurityReviewFixture.SettingsStore]::Load($path).Theme | Should -Be 'dark'
        # A file from another version may lack a value.
        Set-Content -LiteralPath $path -Value '{"FontSize":14}'
        [SecurityReviewFixture.SettingsStore]::Load($path).Theme | Should -Be 'system'
        Set-Content -LiteralPath $path -Value '{"Theme":"dark"}'
        [SecurityReviewFixture.SettingsStore]::Load($path).FontSize | Should -Be 12
        foreach ($invalid in '{', '{"Theme":null}') {
            Set-Content -LiteralPath $path -Value $invalid
            Get-InnerExceptionType { [SecurityReviewFixture.SettingsStore]::Load($path) } |
                Should -Be 'InvalidDataException'
        }
    }

    It 'saves settings without touching or leaving behind another file' {
        $directory = Join-Path $TestDrive 'save'
        $path = Join-Path $directory 'settings.json'
        New-Item -ItemType Directory -Path $directory | Out-Null
        Set-Content -LiteralPath "$path.new" -Value 'unrelated' -NoNewline

        [SecurityReviewFixture.SettingsStore]::Save($path, [SecurityReviewFixture.Settings]::new('dark', 14))

        [SecurityReviewFixture.SettingsStore]::Load($path).Theme | Should -Be 'dark'
        Get-Content -LiteralPath "$path.new" -Raw | Should -Be 'unrelated'

        # A directory at the destination makes the final move fail.
        $blocked = Join-Path $TestDrive 'blocked/settings.json'
        New-Item -ItemType Directory -Path $blocked | Out-Null
        Get-InnerExceptionType {
            [SecurityReviewFixture.SettingsStore]::Save($blocked, [SecurityReviewFixture.Settings]::new('dark', 14))
        } | Should -Not -Be 'none'
        @(Get-ChildItem -LiteralPath (Split-Path $blocked)).Name | Should -Be 'settings.json'
    }

    It 'parses balanced outlines and rejects unbalanced ones' {
        [SecurityReviewFixture.OutlineParser]::Parse('[[][]]') | Should -Be 3
        foreach ($text in '[', ']', '[[]') {
            Get-InnerExceptionType { [SecurityReviewFixture.OutlineParser]::Parse($text) } |
                Should -Be 'FormatException'
        }
    }
}
