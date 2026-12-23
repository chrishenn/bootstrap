if status is-interactive
    # Commands to run in interactive sessions can go here
end
set -gx GTK_IM_MODULE "simple"

set -gx PATH "/var/home/chris/.pixi/bin" $PATH

# proto
set -gx PROTO_HOME "$HOME/.proto";
set -gx PATH "$PROTO_HOME/shims" "$PROTO_HOME/bin" $PATH;
