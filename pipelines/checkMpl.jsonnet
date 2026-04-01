local projectConfig = import 'projectConfig.jsonnet';

local types = ["push", "daily"];
local systems = ["windows", "linux", "macos"];
local compilers = ["old", "new"];

local getEnv(system, compiler) = 
  projectConfig.environment 
  + (if system != "linux" then {DISABLE_FORMAT_CHECK: "true"} else {})
  + (if compiler == "new" then {USE_NEW_COMPILER: "true"} else {});

local getStepName(compiler) = if compiler == "new" then "mpl-check-new" else "mpl-check";

local getPipelineName(t, s, compiler) = 
  "check-mpl-" + (if compiler == "new" then "new-" else "") + t + "-" + s;

local getSystemConfig(system, compiler, triggerType) = {
  trigger: if triggerType == "push" then {
    event: ["push"],
  } else {
    event: ["cron"], 
    cron: ["daily-test"], 
    branch: ["develop"] 
  }
} + if system == "linux" then {
    type: "docker",
    node: {f2: 0},
    steps: [{
      image: "debian:12-slim",
      environment: getEnv(system, compiler),
      name: getStepName(compiler),
      commands: [
        "apt-get update && apt-get install -y --no-install-recommends ca-certificates clang g++ git openssh-client wget curl perl file dos2unix bash coreutils make python3 python3-venv libpq-dev lsb-release software-properties-common gnupg",
        "mkdir -p pipelines",
        "timeout $COMMAND_TIMEOUT_SECONDS git clone --depth 1 --branch $DRONE_PIPELINES_MPL_BRANCH https://$GITEA_TOKEN@gitea.gravilink.org/Infrastructure/drone-pipelines-mpl.git ./pipelines/mpl",
        "timeout $COMMAND_TIMEOUT_SECONDS python3 ./pipelines/mpl/scripts/main.py"
      ]
    }],
  } else if system == "windows" then {
    type: "docker",
    platform: {os: "windows"},
    steps: [{
      name: getStepName(compiler),
      image: "gitea.gravilink.org/common/windows-base:ltsc2022",
      environment: getEnv(system, compiler),
      commands: [
        "cmd /c \"git clone --depth 1 --branch %DRONE_PIPELINES_MPL_BRANCH% https://%GITEA_TOKEN%@gitea.gravilink.org/Infrastructure/drone-pipelines-mpl.git ./pipelines/mpl \"",
        "python ./pipelines/mpl/scripts/main.py"
      ]
    }]
  } else {
    type: "exec",
    platform: {os: "darwin", arch: "arm64"},
    node: {'common-dev-us-macos1': 0},
    steps: [{
      environment: getEnv(system, compiler),
      name: getStepName(compiler),
      commands: [
        "mkdir -p pipelines",
        "gtimeout $COMMAND_TIMEOUT_SECONDS git clone --depth 1 --branch $DRONE_PIPELINES_MPL_BRANCH https://$GITEA_TOKEN@gitea.gravilink.org/Infrastructure/drone-pipelines-mpl.git ./pipelines/mpl",
        "gtimeout $COMMAND_TIMEOUT_SECONDS python3 ./pipelines/mpl/scripts/main.py"
      ]
    }]
  };

local mplCheckPipeline(data) = {
  kind: "pipeline",
  type: data.type,
  name: data.name,
  clone: { depth: 1 },
  [if std.objectHas(data, "node") then "node"]: data.node,
  [if std.objectHas(data, "platform") then "platform"]: data.platform,
  trigger: data.trigger,
  steps: data.steps
};

local configurations = [
  { c: "old", t: "push", s: "linux" },
  { c: "old", t: "push", s: "windows" },
  { c: "old", t: "push", s: "macos" },
  { c: "old", t: "daily", s: "linux" },
  { c: "old", t: "daily", s: "windows" },
  { c: "old", t: "daily", s: "macos" },
];

[
  mplCheckPipeline(
    { name: getPipelineName(cfg.t, cfg.s, cfg.c) } 
    + getSystemConfig(cfg.s, cfg.c, cfg.t)
  )
  for cfg in configurations
]