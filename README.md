# ai-proxy-rules

通用、克制、零私密信息的 **Clash / mihomo** 与 **Surge** 分流规则仓库。

所有规则均来自日常高强度使用（AI 开发、跨境支付/KYC、微信与小程序、macOS + iOS 双端）并长期跑稳的五层分层结构，**不含任何私有节点、域名、IP 或订阅信息**，填入自己的节点即可直接使用。

## 目录结构

```text
ai-proxy-rules/
├── clash/
│   ├── clash-mihomo.yaml          # 通用独立版 Clash / mihomo 配置（替换 proxies 即可用）
│   └── pasarguard-template.yml    # PasarGuard / 订阅面板 Jinja2 模板版
├── surge/
│   ├── surge-universal.conf       # 通用独立版 Surge 配置（iOS + macOS，自包含开箱即用）
│   └── rulesets/
│       ├── telemetry.list         # 精准遥测与 RUM 拦截（100 条，与 Clash 严格同源）
│       ├── cn-ai.list             # 国内 AI 直连（15 条，与 Clash 严格同源）
│       ├── ai-core.list           # 高敏 AI / 支付 / KYC + Anthropic 官方 IP 段
│       └── wechat-direct.list     # 微信 / 小程序 / 微信支付 / 视频号防误杀白名单
├── scripts/
│   └── check-secrets.sh           # 提交前自检脚本（检查私有 IP、PSK、个人域名等）
├── LICENSE
└── README.md
```

## 设计原则

1. **单一默认代理组（不含 `DIRECT`）**  
   Clash 与 Surge 均只保留一个 `🚀 Proxy` 选择组，避免误切成全局直连；需要分流的国内/内网/苹果流量由规则层精确接管。  
   如果你拥有固定住宅 IP，可以自行增加 `AI` / `US` 分组，把 L2 中的高敏 AI / 支付 / KYC 规则指向它们。
2. **五层清晰顺序（先护栏、再 AI、后国内、最后 IP 兜底）**
   - **L1 护栏与精准遥测**：封死 `0.0.0.0/32`；精准拦截 Datadog（含 `us3`/`us5`/`ap1`/`ap2` 区域入口）、Sentry、Statsig、Mixpanel、友盟、Bugly 等遥测域名；微信/小程序/视频号核心域名白名单置顶；WebRTC STUN（`UDP 3478/3479/19302`）走代理防真实 IP 泄漏。
   - **L2 AI 与开发保护**：国内 AI（DeepSeek、Kimi、豆包、通义、智谱、MiniMax 等）优先直连；GitHub / PyPI / Crates 等包仓库显式走代理防误判；Claude 全系 18 域 / OpenAI / xAI / Cursor / Muse / Meta AI / Stripe / Auth0 / Persona / Yoti / hCaptcha / Turnstile / WorkOS / Clerk 与 Anthropic 官方 IP 段（`160.79.104.0/21`、`153.61.208.0/20`、`153.61.224.0/22`，刻意排除通用 Google Cloud 段 `34.8.0.0/16`）统一走代理。
   - **L3 苹果与国内直连**：严格保持 Apple 顺序（国内专属 → NTP → TV+ → 服务接口 → CDN → APNs `17.0.0.0/8` 直连 → 其余服务）；Bing 走代理、Office/OneDrive 直连；Telegram 与海外 CDN 在 GEOIP 之前匹配，避免触发国内 DoH 解析。
   - **L4 IP 补漏与 QUIC 处理**：Clash 对未命中直连的 `UDP 443` 快速拒绝回落到 TCP 提升稳定性；Surge 针对双端做分治——**iOS 保留 `GEOIP,CN` 解析**让冷门小程序域名快速直连，**macOS 强制 `no-resolve`** 严防开发与 AI 工具泄漏本地 DNS。
   - **L5 兜底**：其余流量统一走 `🚀 Proxy`。
3. **广告拦截默认关闭**  
   全量广告规则最容易误杀银行反欺诈脚本、微信小程序和视频号，因此默认关闭不加载；仓库中保留了注释掉的可选配置：
   - Clash：`MetaCubeX/meta-rules-dat` 的 `category-ads-all.mrs`（注释内同时注明了实测的 HaGeZi 上游源）
   - Surge：`ruleset.skk.moe` 的 reject 规则集，统一使用 `REJECT-NO-DROP` 防止 SDK / 小程序因静默丢包卡死转圈

## 使用方式

### Clash / mihomo

- **独立使用**：复制 [clash/clash-mihomo.yaml](clash/clash-mihomo.yaml)，将 `proxies:` 下的占位节点替换为你自己的节点信息，然后导入 FlClash / Clash Verge / mihomo / Clash Mi。
  - 若服务端使用 **Xray >= 26.9.8** 的 VLESS Reality，请保留 `reality-opts.support-x25519mlkem768: true`。
- **PasarGuard 订阅模板**：使用 [clash/pasarguard-template.yml](clash/pasarguard-template.yml) 上传到面板模板管理。

### Surge（iOS & macOS）

- **单文件开箱即用**：复制 [surge/surge-universal.conf](surge/surge-universal.conf)，将 `[Proxy]` 下的 `Node-01` 替换为你的节点，直接导入 Surge 即可。
- **模块化引用**：也可只取 `surge/rulesets/` 下的 `.list` 文件作为远程 `RULE-SET`：
  - `telemetry.list` 建议搭配 `REJECT-NO-DROP,pre-matching`
  - `wechat-direct.list` 与 `cn-ai.list` 建议搭配 `DIRECT`（放在广告与 AI 规则之前）
  - `ai-core.list` 建议搭配 `🚀 Proxy`（或你自己的固定出口组）

## 致谢与上游规则集

- [MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat)
- [Sukka's Surge Rulesets](https://ruleset.skk.moe/)
- [Loyalsoldier/surge-rules](https://github.com/Loyalsoldier/surge-rules)
- [HaGeZi DNS Blocklists](https://github.com/hagezi/dns-blocklists)（可选）

## 自检

提交改动前可运行：

```bash
./scripts/check-secrets.sh
```

## License

MIT
