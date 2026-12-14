.PHONY: build build-backend build-frontend test test-backend test-frontend test-frontend-critical

# These targets orchestrate GitHub-hosted runners; they never compile locally.
.PHONY: ag-verify ag-build ag-prepare ag-release
ag-verify:
	@python3 tools/aethergate/ag.py verify
ag-build:
	@python3 tools/aethergate/ag.py build
ag-prepare:
	@python3 tools/aethergate/ag.py prepare --run-id "$(AG_RUN_ID)" --target "$(AG_TARGET)" --prepared "$(AG_PREPARED)"
ag-release:
	@python3 tools/aethergate/ag.py release --target "$(AG_TARGET)" --prepared "$(AG_PREPARED)" $(if $(filter 1,$(AG_EXECUTE)),--execute,)
AG_PREPARED ?= /tmp/aethergate-prepared.json

FRONTEND_CRITICAL_VITEST := \
	src/i18n/__tests__/localeKeyCompleteness.spec.ts \
	src/api/__tests__/client.spec.ts \
	src/api/__tests__/tokenRefresh.spec.ts \
	src/api/__tests__/keys.bulkUpdate.spec.ts \
	src/composables/__tests__/useModelWhitelist.spec.ts \
	src/components/account/__tests__/OpenAIReferralCell.spec.ts \
	src/components/account/__tests__/OpenAIReferralCell.transport.spec.ts \
	src/components/account/__tests__/OpenAIQuotaResetCell.spark_shadow.spec.ts \
	src/constants/__tests__/platforms.spec.ts \
	src/components/account/__tests__/credentialsBuilder.platformCatalog.spec.ts \
	src/components/account/__tests__/CNProviderQuotaCell.spec.ts \
	src/components/account/__tests__/CreateAccountModal.spec.ts \
	src/components/account/__tests__/EditAccountModal.spec.ts \
	src/components/account/__tests__/credentialsBuilder.spec.ts \
	src/components/account/__tests__/OpenCodeGoProtocolRulesEditor.spec.ts \
	src/components/keys/__tests__/BulkEditKeysModal.spec.ts \
	src/components/admin/user/__tests__/UserPlatformQuotaModal.spec.ts \
	src/views/user/__tests__/KeysView.spec.ts \
	src/api/__tests__/channelMonitorV2.spec.ts \
	src/views/auth/__tests__/LinuxDoCallbackView.spec.ts \
	src/views/auth/__tests__/WechatCallbackView.spec.ts \
	src/views/user/__tests__/PaymentView.spec.ts \
	src/views/user/__tests__/PaymentResultView.spec.ts \
	src/views/user/__tests__/ChannelStatusView.mode.spec.ts \
	src/components/user/profile/__tests__/ProfileInfoCard.spec.ts \
	src/components/user/profile/__tests__/ProfileIdentityBindingsSection.spec.ts \
	src/views/admin/__tests__/SettingsView.spec.ts \
	src/views/admin/__tests__/RiskControlView.spec.ts \
	src/api/__tests__/codex.spec.ts \
	src/components/account/__tests__/AccountStatusIndicator.spec.ts \
	src/components/account/__tests__/ClaudeResetCreditsCell.spec.ts \
	src/components/account/__tests__/ModelWhitelistSelector.spec.ts \
	src/components/account/__tests__/UsageProgressBar.spec.ts \
	src/components/account/__tests__/credentialsBuilder.spec.ts \
	src/components/admin/group/__tests__/GroupModal.cleanup.spec.ts \
	src/components/common/__tests__/PlatformTypeBadge.openaiPlans.spec.ts \
	src/components/keys/__tests__/UseKeyModal.spec.ts \
	src/components/modelPlaza/__tests__/PlazaGroupSection.spec.ts \
	src/components/modelPlaza/__tests__/PlazaModelPricingTable.spec.ts \
	src/composables/__tests__/useModelWhitelist.spec.ts \
	src/utils/__tests__/ccswitchImport.spec.ts \
	src/views/admin/__tests__/DashboardView.spec.ts \
	src/views/admin/__tests__/groupModelAllowlist.spec.ts \
	src/features/channel-monitor-v2/__tests__/designSystem.structure.spec.ts \
	src/features/channel-monitor-v2/__tests__/monitorFormat.spec.ts \
	src/features/channel-monitor-v2/__tests__/monitorZoom.spec.ts \
	src/components/admin/channel/__tests__/PricingEntryCard.modelDefaultPrice.spec.ts

# 一键编译前后端
build: build-backend build-frontend

# 编译后端（复用 backend/Makefile）
build-backend:
	@$(MAKE) -C backend build

# 编译前端（需要已安装依赖）
build-frontend:
	@pnpm --dir frontend run build

# 运行测试（后端 + 前端）
test: test-backend test-frontend

test-backend:
	@$(MAKE) -C backend test

test-frontend:
	@pnpm --dir frontend run lint:check
	@pnpm --dir frontend run typecheck
	@$(MAKE) test-frontend-critical

test-frontend-critical:
	@pnpm --dir frontend exec vitest run $(FRONTEND_CRITICAL_VITEST)
