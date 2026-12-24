param (
    [switch] $hw_auto
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

function inst_gcm (
    [parameter(Mandatory = $true)][ValidateNotNullOrEmpty()][string] $name
) {
    return [bool](gcm $name -ea 0)
}

function credentials {
    if (! $env:FNOX_AGE_KEY) {
        $env:FNOX_AGE_KEY = (mise exec fnox -- fnox get FNOX_AGE_KEY)
        if (! $env:FNOX_AGE_KEY) {
            write-host -f r "abort: FNOX_AGE_KEY not set and fnox get failed"
            return 1
        }
    }
    if (! $env:GITHUB_TOKEN) {
        $env:GITHUB_TOKEN = (mise exec fnox -- fnox get GITHUB_TOKEN)
        if (! $env:GITHUB_TOKEN) {
            write-host -f r "abort: GITHUB_TOKEN not set and fnox get failed"
            return 1
        }
    }
    write-host -f c "required vars set"
}

function hw_detect {
    # functions from chplib are found automatically, but types don't appear until you touch the chplib module
    # 'touch' in this case could mean `get-command hw_cpu`, or `import-module chplib -force`, etc
    scoop install chplib
    import-module chplib -force
    $envs = @()
    $cput = hw_cpu
    if ($cput -eq [Cpu]::amd) {
        $envs += "amdcpu"
    }
    if ($cput -eq [Cpu]::intel) {
        $envs += "intelcpu"
    }
    if (hw_amdapu) {
        $envs += "amdapu"
    }
    if (hw_intelapu) {
        $envs += "intelapu"
    }
    if (hw_intelwifi) {
        $envs += "intelwifi"
    }
    if (hw_nvgpu) {
        $envs += "nvgpu"
    }
    return $envs
}

function init (
    [bool] $hw_auto = $false
) {
    # todo: it would be nice to use the mise install script here, but the pwsh installer appears to take ~60s to activate mise?
    if (! (inst_gcm mise)) {
        write-host -f c 'mise not installed; attempting scoop install'
        if (! (inst_gcm scoop)) {
            write-host -f c 'scoop not installed: installing scoop'
            iex "& {$(irm get.scoop.sh -useb)} -RunAsAdmin"
        }
        scoop install mise
    }
    credentials
    (&mise activate pwsh) | Out-String | Invoke-Expression

    $envs = @()
    if ($env:MISE_ENV) {
        $envs += $env:MISE_ENV.split(',').trim()
    }
    if ($hw_auto) {
        $envs += hw_detect
        $envs = $envs | select -unique
    }
#    $envs = $envs | % { "`"" + $_ + "`"" }
    $envs = $envs -join ","

    # --config-dir requires this removed
    rm -r -force ~/.config/mise -ea 0

    # todo: bootstrap.secrets for sys files depend on fnox global secrets being loaded first by dotfiles; hence two bootstrap runs here
    # todo: is fnox required for the first --only-dotfiles bootstrap call?
    $repo = "https://github.com/chrishenn/bootstrap.git"
    $dir = "$HOME/Projects/bootstrap"
    $cfg = "home/.config/mise"
#    if ($envs) {
#        $env:MISE_ENV = $envs
#        mise bootstrap --prompt-vars --from "$repo" --from-dir "$dir" --config-dir "$cfg" --update -y --force-dotfiles --only dotfiles --save-env
#    } else {
#        try {ri $env:MISE_ENV} catch {}
#        mise bootstrap --prompt-vars --from "$repo" --from-dir "$dir" --config-dir "$cfg" --update -y --force-dotfiles --only dotfiles
#    }
#    # fnox not reliably loading secrets from config into script context, so I use `fnox exec` here
#    mise exec fnox -- fnox exec -- mise bootstrap --from "$repo" --from-dir "$dir" --skip-dirty --update -y

    # todo: switch on --save-env
#	mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg"--skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles --save-env
	# todo: so we apply fnox config dotfiles, then fail to hydrate fnox secrets into env, so dotfiles fails - maybe do fnox get as before?
    # after this command fails, fnox loads secrets into shell and the following dotfiles apply succeeds
    mise bootstrap --from "$repo" --from-dir "$dir" --config-dir "$cfg"--skip-dirty --update -y --prompt-vars --force-dotfiles --only dotfiles
    mise i
    (&fnox activate pwsh) | Out-String | Invoke-Expression
    mise bootstrap --from "$repo" --from-dir "$dir" --skip-dirty --update -y
}

init $hw_auto
