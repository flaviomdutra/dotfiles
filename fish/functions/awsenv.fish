function awsenv --description 'Select a native AWS CLI profile for this shell'
    set -l profile
    set -l login 0
    if test (count $argv) -eq 0
        set -l profiles (aws configure list-profiles)
        or return 1
        if not set -q profiles[1]
            echo 'No profiles. Run bash ~/.config/setup.sh aws add first.' >&2
            return 1
        end
        set profile (printf '%s\n' $profiles | fzf --prompt='AWS profile > ' --no-multi)
        or return 1
    else if test (count $argv) -eq 2
        set profile "$argv[1]-$argv[2]"
    else if test (count $argv) -eq 1
        switch "$argv[1]"
            case list
                aws configure list-profiles
                return $status
            case off
                set -eg AWS_PROFILE
                return 0
            case current
                echo "Profile: "(set -q AWS_PROFILE; and echo "$AWS_PROFILE"; or echo '(AWS default chain)')
                aws sts get-caller-identity --no-cli-pager
                return $status
            case login
                if not set -q AWS_PROFILE
                    echo 'Select a profile first.' >&2
                    return 1
                end
                set profile "$AWS_PROFILE"
                set login 1
            case '*'
                set profile "$argv[1]"
        end
    else
        echo 'Usage: awsenv [list|current|login|off|PROFILE|COMPANY ENV]' >&2
        return 1
    end

    for key in AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_DEFAULT_PROFILE AWS_WEB_IDENTITY_TOKEN_FILE AWS_ROLE_ARN
        if set -q $key
            echo "Clear $key before switching profiles." >&2
            return 1
        end
    end
    if not contains -- "$profile" (aws configure list-profiles)
        echo 'Unknown AWS profile. Run awsenv list.' >&2
        return 1
    end

    set -l sso 0
    for key in sso_session sso_start_url
        if aws configure get $key --profile "$profile" >/dev/null 2>&1
            set sso 1
            break
        end
    end
    if test $login -eq 1
        if test $sso -eq 0
            echo 'This profile does not use direct SSO.' >&2
            return 1
        end
        aws sso login --profile "$profile"; or return 1
    end

    # Keep the previous selection until the new identity is verified.
    if test $sso -eq 1; and test $login -eq 0
        aws sts get-caller-identity --profile "$profile" --no-cli-pager 2>/dev/null; or begin
            aws sso login --profile "$profile"; or return 1
            aws sts get-caller-identity --profile "$profile" --no-cli-pager; or return 1
        end
    else
        aws sts get-caller-identity --profile "$profile" --no-cli-pager; or return 1
    end
    set -gx AWS_PROFILE "$profile"
    if set -q AWS_REGION; or set -q AWS_DEFAULT_REGION
        echo 'An environment variable overrides the profile region.' >&2
    end
    string match -qi '*-audit' -- "$profile"; and echo 'Check the permitted scope before using AUDIT.'
    return 0
end
