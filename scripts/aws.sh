# Store account details only in the AWS CLI's native profile files.
configure_aws() {
  local company environments region env profile existing
  local -a names
  case ${1:-add} in
    list) aws configure list-profiles; return ;;
    add) ;;
    *) die "Usage: bash setup.sh aws [add|list]" ;;
  esac
  command -v aws >/dev/null || brew install awscli
  read -r -p "Company alias (e.g. acme): " company
  read -r -p "Environments separated by spaces: " environments
  read -r -p "Workload region (leave blank to choose per profile): " region
  [[ $company =~ ^[[:alnum:]][[:alnum:]_-]*$ ]] || die "Invalid alias."
  [[ -z $region || $region =~ ^[a-z][a-z0-9-]+$ ]] || die "Invalid region."
  read -r -a names <<< "$environments"
  [[ ${#names[@]} -gt 0 ]] || die "Enter at least one environment."
  for env in "${names[@]}"; do
    [[ $env =~ ^[[:alnum:]][[:alnum:]_-]*$ ]] || die "Invalid environment."
  done
  echo "Use a separate SSO session name for each organization. The SSO region can differ from the workload region."
  for env in "${names[@]}"; do
    profile="$company-$env"
    existing=$(aws configure list-profiles)
    if grep -Fxq "$profile" <<< "$existing"; then
      echo "Keeping existing profile $profile."
      continue
    fi
    echo "Configure $profile"
    aws configure sso --profile "$profile"
    if [[ -n $region ]]; then
      aws configure set region "$region" --profile "$profile"
    fi
  done
}
