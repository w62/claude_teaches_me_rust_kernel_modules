# Source this in every new terminal:  source env.sh   (bash or zsh, from the course root)
# It points at the project-local Rust toolchain; nothing in $HOME is changed.
if [ ! -f "$PWD/env.sh" ]; then
    echo "Run 'source env.sh' from the course root directory." >&2
    return 1
fi
export COURSE="$PWD"
export RUSTUP_HOME="$COURSE/.toolchain/rustup"
export CARGO_HOME="$COURSE/.toolchain/cargo"
export KDIR="$COURSE/build"     # kernel build output; modules build against this
case ":$PATH:" in
    *":$CARGO_HOME/bin:"*) ;;
    *) export PATH="$CARGO_HOME/bin:$PATH" ;;
esac
