#Requires -Module Pester
<#
.SYNOPSIS
    Pester tests for .github/hooks/secret-rule.ps1
    Run: Invoke-Pester .github/scripts/tests/secret-rule.Tests.ps1 -Output Detailed
#>

Describe "secret-rule.ps1" {
    BeforeAll {
        # Pester v5: top-level variables are not in scope during It-block execution.
        # Define shared state here so all contexts and It blocks can access it.
        $script:hookPath = Resolve-Path "$PSScriptRoot/../../hooks/secret-rule.ps1"
        $script:engine = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }

        function Invoke-Hook {
            param([string]$JsonInput)
            $result = $JsonInput | & $script:engine -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $script:hookPath 2>&1
            return @{
                ExitCode = $LASTEXITCODE
                Output   = $result
            }
        }
    }

    Context "Empty / non-JSON input" {
        It "allows empty stdin (exit 0)" {
            $r = "" | & $script:engine -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $script:hookPath 2>&1
            $LASTEXITCODE | Should -Be 0
        }

        It "allows non-JSON stdin (exit 0)" {
            $r = "plain text" | & $script:engine -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $script:hookPath 2>&1
            $LASTEXITCODE | Should -Be 0
        }

        It "allows JSON without tool_input (exit 0)" {
            $r = '{"other":"value"}' | & $script:engine -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $script:hookPath 2>&1
            $LASTEXITCODE | Should -Be 0
        }

        It "allows JSON with empty tool_input (exit 0)" {
            $r = '{"tool_input":{}}' | & $script:engine -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $script:hookPath 2>&1
            $LASTEXITCODE | Should -Be 0
        }
    }

    Context "Allowed: clean content" {
        It "allows normal file write with no secrets" {
            $json = '{"tool_input":{"path":"src/app.cs","content":"public class App { }"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }

        It "allows content with word token in variable name (no value)" {
            $json = '{"tool_input":{"content":"var tokenCount = 0;"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }
    }

    Context "Blocked: private key material" {
        It "blocks RSA private key header" {
            $json = '{"tool_input":{"content":"-----BEGIN RSA PRIVATE KEY-----\nMIIEpAIBAAK..."}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks OPENSSH private key header" {
            $json = '{"tool_input":{"content":"-----BEGIN OPENSSH PRIVATE KEY-----\nb3BlbnNzaC..."}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Blocked: GitHub tokens" {
        It "blocks ghp_ token" {
            $t = "ghp_" + "ABCDEFGHIJKLMNOPQRSTUVWXYZabcde123456"
            $json = "{`"tool_input`":{`"content`":`"token = $t`"}}"
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks gho_ token" {
            $t = "gho_" + "ABCDEFGHIJKLMNOPQRSTUVWXYZabcde1"
            $json = "{`"tool_input`":{`"content`":`"Authorization: Bearer $t`"}}"
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Blocked: AWS access key" {
        It "blocks AKIA key pattern" {
            $t = "AKIA" + "IOSFODNN7EXAMPLE"
            $json = "{`"tool_input`":{`"content`":`"aws_access_key_id = $t`"}}"
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Blocked: Slack token" {
        It "blocks xoxb- token" {
            $t = "xoxb-" + "1234567890-abcdefghijk"
            $json = "{`"tool_input`":{`"content`":`"SLACK_TOKEN=$t`"}}"
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Blocked: inline credentials" {
        It "blocks password in double quotes" {
            $json = '{"tool_input":{"content":"password = \"supersecretvalue123\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks api_key assignment" {
            $json = "{`"tool_input`":{`"content`":`"api_key = 'abcdefghijklmnopqrstuvwxyz12'`"}}"
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks client_secret assignment" {
            $json = '{"tool_input":{"content":"client_secret: \"my-very-long-secret-value\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Blocked: Luhn-valid card number (BR-LOG-002)" {
        It "blocks Luhn-valid Visa test card 4111111111111111" {
            $json = '{"tool_input":{"content":"card = 4111111111111111"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks Luhn-valid Mastercard test card 5500005555555559" {
            $json = '{"tool_input":{"content":"pan: 5500005555555559"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Allowed: non-Luhn 16-digit numbers (order IDs, phone, random)" {
        It "allows non-Luhn 16-digit order ID 1234567890123456" {
            $json = '{"tool_input":{"content":"order_id = 1234567890123456"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }

        It "allows non-Luhn 16-digit random number 9999999999999999" {
            $json = '{"tool_input":{"content":"ref = 9999999999999999"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }

        It "allows 15-digit number (not 16 digits)" {
            $json = '{"tool_input":{"content":"id = 123456789012345"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }
    }

    Context "Array tool_input fields scanned" {
        It "blocks secret inside array string element" {
            $json = '{"tool_input":{"lines":["normal line","password = \"secretpassword123\""]}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Blocked: 15-digit Amex/Diners PAN (BR-LOG-002)" {
        It "blocks Luhn-valid Amex test card 371449635398431 (prefix 37)" {
            $json = '{"tool_input":{"content":"card = 371449635398431"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks Luhn-valid Amex test card 378282246310005 (prefix 37)" {
            $json = '{"tool_input":{"content":"pan: 378282246310005"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks Luhn-valid Diners test card 36700102000000 prefix-36 extended" {
            # 14-digit Diners are NOT matched by the 15-digit check — confirm allowed
            $json = '{"tool_input":{"content":"id = 36700102000000"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }
    }

    Context "Allowed: 15-digit non-Amex prefixes pass through" {
        It "allows non-Luhn 15-digit number starting with 34 (fails Luhn)" {
            $json = '{"tool_input":{"content":"id = 340000000000001"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }

        It "allows 15-digit number with non-34/36/37/38 prefix" {
            # 15-digit starting with 55 — not matched by prefix filter
            $json = '{"tool_input":{"content":"order = 550000000000001"}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }
    }

    Context "Blocked: short inline credentials (8-11 chars)" {
        It "blocks 8-char quoted password" {
            $json = '{"tool_input":{"content":"password = \"P@ss1234\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }

        It "blocks 10-char quoted api_key" {
            $json = '{"tool_input":{"content":"api_key = \"a1b2c3d4e5\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 2
        }
    }

    Context "Allowed: credential placeholders not blocked" {
        It "allows placeholder with dollar sign" {
            $json = '{"tool_input":{"content":"password = \"$MY_PASS\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }

        It "allows placeholder with double-brace" {
            $json = '{"tool_input":{"content":"api_key = \"{{API_KEY}}\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }

        It "allows placeholder with angle bracket" {
            $json = '{"tool_input":{"content":"secret = \"<your-secret>\""}}'
            $r = Invoke-Hook $json
            $r.ExitCode | Should -Be 0
        }
    }
}