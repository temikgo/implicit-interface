{
  kind: "pipeline",
  type: "docker",
  name: "check-common",
  clone: {
    disable: true,
  },
  node: {
    f2: 0,
  },
  trigger: {
    event: ["pull_request"],
    action: {
      exclude: ["closed"],
    },
  },
  steps: [
    {
      name: "check-common",
      image: "alpine/git",
      environment: {
        GITEA_TOKEN: { from_secret: "GITEA_CI_USER_ACCESS_TOKEN" },
      },
      commands: [
        "apk add --no-cache grep dos2unix",
        "mkdir -p pipelines",
        "git clone --depth=1 https://$GITEA_TOKEN@gitea.gravilink.org/Infrastructure/drone-pipelines-common.git ./pipelines/common || echo \"Directory exists, continuing...\"",
        "chmod +x ./pipelines/common/entry_point.sh",
        "dos2unix ./pipelines/common/entry_point.sh",
        "sh ./pipelines/common/entry_point.sh pull_request",
      ],
    },
  ],
}
