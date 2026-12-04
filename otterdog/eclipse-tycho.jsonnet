local orgs = import 'vendor/otterdog-defaults/otterdog-defaults.libsonnet';

orgs.newOrg('technology.tycho', 'eclipse-tycho') {
  webhooks+: [
    orgs.newOrgWebhook('https://ci.eclipse.org/tycho/github-webhook/') {
      content_type: "json",
      events+: [
        "pull_request",
        "push"
      ],
    },
  ],
  settings+: {
    description: "",
    name: "Eclipse Tycho™",
    web_commit_signoff_required: false,
    workflows+: {
      default_workflow_permissions: "write",
    },
  },
  secrets+: [
      orgs.newOrgSecret('COPILOT_TOKEN') {
      value: "pass:bots/technology.tycho/github.com/copilot-token",
    },
  ],
  actions_policies+: [
    orgs.newOrgActionsPolicy('allow-pull-request-target') {
      include_repo_names: [
        "tycho"
      ],
      include_workflows: [
        ".github/workflows/backport.yml"
      ],
      allowed_events: [
        "pull_request_target"
      ],
    },
  ],
  _repositories+:: [
    orgs.newRepo('eclipse-tycho.github.io') {
      allow_merge_commit: true,
      allow_update_branch: false,
      delete_branch_on_merge: false,
      gh_pages_build_type: "legacy",
      gh_pages_source_branch: "main",
      gh_pages_source_path: "/",
      web_commit_signoff_required: false,
      workflows+: {
        default_workflow_permissions: "write",
      },
      environments: [
        orgs.newEnvironment('github-pages') {
          branch_policies+: [
            "main",
            "master"
          ],
          deployment_branch_policy: "selected",
        },
      ],
    },
    orgs.newRepo('tycho') {
      allow_auto_merge: true,
      delete_branch_on_merge: true,
      dependabot_security_updates_enabled: true,
      description: "Tycho project repository (tycho)",
      has_discussions: true,
      homepage: "https://tycho.eclipseprojects.io",
      topics+: [
        "build-tool",
        "eclipse",
        "java",
        "maven",
        "osgi"
      ],
      web_commit_signoff_required: false,
      workflows+: {
        default_workflow_permissions: "write",
      },
      secrets: [
        orgs.newRepoSecret('GIST_TOKEN') {
          value: "********",
        },
        orgs.newRepoSecret('TYCHO_GITLAB_API_TOKEN') {
          value: "pass:bots/technology.tycho/gitlab.eclipse.org/api-token",
        },
        orgs.newRepoSecret('TYCHO_SITE_PAT') {
          value: "********",
        },
      ],
      rulesets: [
        orgs.newRepoRuleset('release-branches') {
          bypass_actors+: [
            "#Write"
          ],
          include_refs+: [
            "refs/heads/main",
            "refs/heads/tycho-2.7.x",
            "refs/heads/tycho-3.0.x",
            "refs/heads/tycho-4.0.x",
            "refs/heads/tycho-5.0.x"
          ],
          required_pull_request+: {
            required_approving_review_count: 0,
            dismisses_stale_reviews: true,
          },
          required_status_checks+: {
            status_checks+: [
              "call-license-check / check-licenses",
              "continuous-integration/jenkins/pr-head"
            ],
          },
        },
      ],
    },
  ],
} + {
  # snippet added due to 'https://github.com/EclipseFdn/otterdog-configs/blob/main/blueprints/add-dot-github-repo.yml'
  _repositories+:: [
    orgs.newRepo('.github')
  ],
}
