# Blood CLI completions for Oh My Zsh.
# Command and option lists follow `blood --help-all` (Blood 0.0.30).

_blood() {
  local context state line
  local cmd='' cmd_index=0 word_index
  local -a commands global_opts opts subcommands

  commands=(
    'check:Typecheck and check ownership'
    'test:Run tests'
    'build:Compile a binary, library, WebAssembly module, or IR'
    'run:Build and run an entry or .blood script'
    'lint:Run soundness, style, and dead-code lints'
    'map:Show workspace tree, module dependencies, or outline'
    'show:Inspect symbols'
    'profile:Diagnose runtime and compiler performance'
    'bench:Run statistical benchmarks'
    'new:Create a package, library, or workspace'
    'load:Load a checkout into the Blood store'
    'pkg:Manage dependencies'
    'cache:Manage the compiler cache'
    'toolchain:Manage compiler versions'
    'update:Update Blood'
    'lsp:Start the language server'
    'rewrite:Rewrite code between Blood versions'
    'guide:Read the Blood guide'
  )

  global_opts=(
    '(-h --help)'{-h,--help}'[Show help]'
    '(-V --version)'{-V,--version}'[Show version]'
    '--help-all[Show all commands and options]'
    '--db[Use a Blood store directory]:directory:_directories'
    '--slot[Select a store slot]:name:'
    '--store-branch[Select a store branch]:name:'
    '--json[Use JSON output]'
    '--color[Set color mode]:when:(auto always never)'
    '--no-color[Disable color output]'
    '--format[Set output format]:format:(tty compact json)'
    '--frozen[Use locked dependencies and stay offline]'
    '--read-only-store[Do not write to the store]'
    '--self-profile[Profile compiler work]'
    '--self-profile-json[Write compiler profile as JSON]'
    '--self-profile-trace[Write a compiler trace]:file:_files'
    '--all-errors[Show all errors]'
  )

  # Find the first non-global-option word, allowing global flags before a verb.
  for (( word_index = 2; word_index < CURRENT; word_index++ )); do
    case ${words[word_index]} in
      --db|--slot|--store-branch|--color|--format|--self-profile-trace)
        (( word_index++ ))
        ;;
      -* ) ;;
      * ) cmd=${words[word_index]}; cmd_index=$word_index; break ;;
    esac
  done

  if (( cmd_index == 0 )); then
    _arguments -s -S "${global_opts[@]}" \
      '1:Blood command:->command' '*:argument:_files' && return
    if [[ $state == command ]]; then
      _describe -t commands 'Blood command' commands
    fi
    return
  fi

  # Complete nested command names before command-specific arguments.
  if (( CURRENT == cmd_index + 1 )); then
    case $cmd in
      pkg)
        subcommands=(
          'add:Add a dependency'
          'remove:Remove a dependency'
          'update:Update dependencies'
          'lock:Update the package lock'
          'fetch:Fetch dependencies'
          'why:Explain why a dependency is present'
          'info:Show package information'
          'search:Search packages'
          'show:Inspect a package'
          'graph:Show the dependency graph'
        )
        _describe -t commands 'pkg command' subcommands
        ;;
      toolchain)
        subcommands=(
          'install:Install a compiler version'
          'list:List installed compiler versions'
          'default:Set the default compiler version'
          'use:Select a compiler version for this project'
        )
        _describe -t commands 'toolchain command' subcommands
        ;;
      cache)
        subcommands=('prune:Remove old cache entries')
        _describe -t commands 'cache command' subcommands
        ;;
      *)
        opts=("${global_opts[@]}")
        _arguments -s -S "${opts[@]}" '*:argument:_files'
        ;;
    esac
    return
  fi

  local subcommand=${words[cmd_index+1]}
  opts=("${global_opts[@]}")
  case $cmd in
    check)
      opts+=( '--offline[Do not access the network]' )
      ;;
    test)
      opts+=(
        '*-k[Filter tests by text]:text:'
        '*--exact[Match test names exactly]'
        '--tag[Run tests with a tag]:tag:'
        '*--skip-tag[Skip tests with a tag]:tag:'
        '-x[Stop after the first failure]'
        '--fail-fast[Stop after the first failure]'
        '--all-reaching[Include all reaching tests]'
        '--list[List matching tests]'
        '--last[Run the last selected tests]'
        '--failed[Run failed tests]'
        '--dev[Use the development build]'
        '--release[Use the release build]'
        '--guard[Enable guard checks]'
        '--asan[Enable AddressSanitizer]'
        '--tsan[Enable ThreadSanitizer]'
        '--ubsan[Enable UndefinedBehaviorSanitizer]'
        '--seed[Set a random seed]:seed:'
        '--seeds[Run a seed range]:range:'
        '--fuzz[Generate test inputs]:count or duration:'
        '--replay[Replay a failing test]:token:'
        '--trials[Set property-test trials]:count:'
        '--shrink-probes[Set shrink probes]:count:'
        '--engine[Select the test engine]:engine:(vm native)'
        '--trace[Trace a test]:test or token:'
        '--timeout[Set a timeout]:seconds or test=seconds:'
        '--show-output[Show test output]'
        '--update[Update snapshots]'
        '--slowest[Show the slowest tests]:count:'
        '--offline[Do not access the network]'
      )
      ;;
    build)
      opts+=(
        '-o[Set the output path]:path:_files'
        '--dev[Use the development build]'
        '--release[Use the release build]'
        '--emit[Select output type]:type:(exe dylib cdylib staticlib ir)'
        '--export-rt[Export the runtime]'
        '--opt[Set optimization level]:level:(0 1 2 3 s z)'
        '--lto[Set link-time optimization]:mode:(off thin full)'
        '--pgo[Set profile-guided optimization mode]:mode:'
        '--asan[Enable AddressSanitizer]'
        '--tsan[Enable ThreadSanitizer]'
        '--ubsan[Enable UndefinedBehaviorSanitizer]'
        '--symbols[Include symbols]'
        '--emit-header[Write a header]:path:_files'
        '--rt-prefix[Set runtime symbol prefix]:name:'
        '--state-type[Set state type]:type:'
        '--target[Select target triple]:triple:'
        '--wasm-stack-size[Set WebAssembly stack size]:bytes:'
        '--offline[Do not access the network]'
      )
      ;;
    run)
      opts+=(
        '--dev[Use the development build]'
        '--release[Use the release build]'
        '--symbols[Include symbols]'
        '--target[Select target triple]:triple:'
        '--offline[Do not access the network]'
      )
      ;;
    lint)
      opts+=(
        '--fix[Apply safe fixes]'
        '--dry-run[Preview fixes]'
        '--dead[Check for dead code]'
        '--entry[Set an entry point]:name:'
        '--offline[Do not access the network]'
      )
      ;;
    map)
      opts+=(
        '--in[Add a search directory]:directory:_directories'
        '--file[Add a source file]:path:_files'
        '--sig[Show signatures]'
        '--docs[Show documentation]'
        '--deps[Show dependencies]'
        '--hotspots[Show hotspots]'
        '--outline[Show an outline]'
        '--kind[Filter symbol kind]:kind:(fn type trait impl test)'
        '--names[Show names]'
        '--all[Include all results]'
        '--limit[Limit results]:count:'
      )
      ;;
    show)
      opts+=(
        '--sig[Show signatures]'
        '--docs[Show documentation]'
        '--callers[Show callers]'
        '--kind[Filter caller kind]:kind:(calls types traits impls all)'
        '--all[Include all callers]'
        '--expanded[Show expanded source]'
      )
      ;;
    profile)
      opts+=(
        '--bin[Use a binary]:path:_files'
        '--profdata[Read profile data]:path:_files'
        '--cdylib[Profile a shared library]'
        '--static[Profile a static binary]'
        '--release[Use the release build]'
        '--sample[Use sampling]'
        '--lines[Show line-level data]'
        '--callers[Filter callers]:text:'
        '--sampler[Set sampler mode]:mode:'
        '--folded[Write folded stacks]:path:_files'
        '--samply[Export for samply]'
        '--prove[Prove performance properties]'
        '--alloc[Profile allocations]'
        '--heap-live[Profile live heap]'
        '--against[Compare with a command]:command:'
        '--threads[Set thread list]:list:'
        '--fn[Filter by function]:text:'
        '--asm[Show assembly]'
        '--diff-asm[Compare assembly]:path[:symbol]:_files'
        '--mca[Run machine-code analysis]'
        '--limit[Limit results]:count:'
        '--runs[Set run count]:count:'
        '--warmup[Set warmup count]:count:'
        '--allow-exit[Allow exit codes]:codes:'
        '--no-checksum[Skip checksums]'
        '--bytes[Set byte count]:count:'
        '--sums[Write sums]:path:_files'
        '--save[Save profile]:tag or path:_files'
        '--compare[Compare profile]:tag or path:_files'
        '--target[Select target triple]:triple:'
      )
      ;;
    bench)
      opts+=(
        '-k[Filter benchmarks]:text:'
        '--samples[Set sample count]:count:'
        '--warmup-ms[Set warmup duration]:milliseconds:'
        '--min-ms[Set minimum duration]:milliseconds:'
        '--hw[Include hardware counters]'
        '--compare[Compare with a reference]:reference:'
        '--save[Save results]:path or name:'
        '--sums[Write sums]:path:_files'
        '--twin[Select benchmark twin]:name:'
      )
      ;;
    new)
      opts+=(
        '--name[Set package name]:name:'
        '--lib[Create a library]'
        '--workspace[Create a workspace]'
      )
      ;;
    load)
      opts+=( '--stage-only[Stage the checkout without activating it]' )
      ;;
    pkg)
      case $subcommand in
        add) opts+=( '--dry-run[Preview changes]' ) ;;
        remove) ;;
        update) opts+=( '--dry-run[Preview changes]' ) ;;
        lock|fetch|why|info|search|show|graph) ;;
      esac
      ;;
    cache)
      if [[ $subcommand == prune ]]; then
        opts+=(
          '--max-gb[Set the cache size limit]:gigabytes:'
          '--dry-run[Preview cache cleanup]'
        )
      fi
      ;;
    toolchain)
      ;;
    update)
      opts+=(
        '--check[Check whether an update is available]'
        '--offline[Do not access the network]'
      )
      ;;
    lsp)
      opts+=( '--stdio[Use standard input and output]' )
      ;;
    rewrite)
      opts+=(
        '--to[Target Blood version]:version:'
        '--from[Source Blood version]:version:'
        '--pass[Select a rewrite pass]:name:'
        '--apply[Apply the rewrite]'
        '--allow-dirty[Allow a dirty checkout]'
        '--in[Add a target directory]:directory:_directories'
        '--list[List available rewrite passes]'
      )
      ;;
    guide)
      subcommands=(
        'list:List guide topics'
        'language:Language guide'
        'cli:Command-line guide'
        'std:Standard library guide'
        'packages:Packages guide'
        'ffi:Foreign-function interface guide'
        'effects:Effects guide'
        'bytes:Bytes guide'
        'concurrency:Concurrency guide'
        'resilience:Resilience guide'
        'http:HTTP guide'
        'telemetry:Telemetry guide'
        'testing:Testing guide'
        'ui:UI guide'
        'perf:Performance guide'
        'style:Style guide'
        'naming:Naming guide'
        'upgrading:Upgrade guide'
      )
      _describe -t topics 'guide topic' subcommands
      return
      ;;
  esac

  # Complete subcommand arguments for the nested command families.
  if [[ $cmd == toolchain ]]; then
    case $subcommand in
      install|default|use) opts+=( '*:version:' ) ;;
      list) ;;
    esac
  elif [[ $cmd == pkg ]]; then
    case $subcommand in
      add|remove|update|lock|fetch|why|info|search|show|graph)
        opts+=( '*:package or query:' )
        ;;
    esac
  fi

  _arguments -s -S "${opts[@]}" '*:argument:_files'
}

compdef _blood blood
