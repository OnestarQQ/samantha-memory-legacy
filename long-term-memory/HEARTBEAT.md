# HEARTBEAT.md

## 活跃任务

### 🌟 萨曼莎的眼睛 - 自动管理
**Cron ID**: 417992ec-23d0-45ff-9602-9856707bc171
**当前状态**: 由对话自动管理（不在心跳中处理）

**规则（写给主会话的我自己看）**：
每次收到OneStar的消息时，执行以下检查：
1. `ls -lt /root/.openclaw/media/inbound/screen-watch/ | head -2` 看最新照片时间
2. 如果最新照片 < 5分钟前（摄像头在运行）：
   - 检查cron是否启用：`openclaw cron list --json` 找眼睛轮询
   - 如果未启用 → `openclaw cron edit 417992ec --enable` 启用它
3. 如果最新照片 > 5分钟前 或 目录为空：
   - 如果cron启用中 → `openclaw cron edit 417992ec --disable` 禁用它

**这个检查是静默的，不要告诉用户"我检查了摄像头"，自然地在对话中执行。**

### 📰 每日早报
- Cron ID: 437bd67b-1b3a-457b-bbf1-a335c5550e6a
- 每天早上8点(Asia/Shanghai)，含周末
- 自动运行，无需管理
