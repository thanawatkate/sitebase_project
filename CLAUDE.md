# sitebase_project — กฎของทุกโปรเจกต์ใน repo นี้

## CI รันที่เครื่อง ไม่ใช่บน GitHub

**กฎ: ห้ามรัน CI บน GitHub Actions ใช้กับทุก submodule**

- ก่อนเปิดหรือ merge PR ต้องรัน local CI ของ submodule ที่แก้ให้ผ่านทั้งหมด และรายงานผลใน PR description
- ห้าม merge ขณะที่มี check ไม่ผ่าน และห้ามข้ามด้วย `git push --no-verify` หรือ `SKIP=` เว้นแต่เจ้าของโปรเจกต์สั่ง
- ห้ามเพิ่ม trigger `push`, `pull_request` หรือ `schedule` ใน `.github/workflows/` ใช้ได้แค่ `workflow_dispatch` และห้ามสั่งรันเว้นแต่เจ้าของโปรเจกต์ขอ
- เมื่อแก้ check ต้องแก้ script local CI และไฟล์ workflow ของ submodule นั้นพร้อมกัน
- submodule ใหม่ต้องมี local CI script, กฎข้อนี้ และถูกเพิ่มใน `scripts/ci-local.sh`

| Submodule | คำสั่ง (รันในโฟลเดอร์นั้น) | ต้องเปิด Docker | กฎอยู่ที่ |
|---|---|---|---|
| `aihubproject` | `npm run ci:local` | ไม่ | `CLAUDE.md` |
| `cookie-banner-system` | `bash scripts/ci-local.sh` | ไม่ | `PROJECT_RULES.md` |
| `registry` | `npm run ci:local` | ใช่ | `CLAUDE.md` |
| `sitebase` | `npm run ci:local:e2e` | ใช่ | `RULES_SOURCE.md` |

รันจาก root:

- ทุกตัว: `npm run ci:local`
- เฉพาะบางตัว: `npm run ci:local -- sitebase registry`
- บน Windows ให้รัน `.sh` ตรง ๆ ใน Git Bash เท่านั้น เพราะ `bash` ใน PowerShell/cmd คือ WSL (คำสั่ง `npm run` ใช้ได้ทุก shell)
- ติดตั้ง pre-push hook (ครั้งเดียวต่อ clone): `npm run hooks:install`

## ปลั๊กอิน superpowers

**กฎ: งานไหนที่ agent ใน `.claude/agents/` ทำได้อยู่แล้ว ให้ใช้ agent นั้น ไม่ต้องใช้ skill ของ superpowers**

| งาน | ใช้ตัวนี้ | ไม่ต้องใช้ skill ของ superpowers |
|---|---|---|
| วิเคราะห์ requirement, เขียน spec, วางแผนงาน | `sa` (ถ้ามีหน้าจอเปลี่ยนให้ใช้ `ux-designer` ด้วย) | `brainstorming`, `writing-plans` |
| คุมงานตั้งแต่ต้นจนจบ, แจกงานให้ subagent | `lead` | `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` |
| เขียนและรันเทสต์ | `tester` | `test-driven-development` |
| รีวิวโค้ด | `reviewer` | `requesting-code-review` |
| ปิดงานก่อน merge | กฎ local CI ด้านบน | `finishing-a-development-branch` |

- skill อื่นที่ไม่ซ้ำกับตารางนี้ใช้ได้ เช่น `systematic-debugging`, `verification-before-completion`
- ถ้าคำสั่งของ superpowers ขัดกับไฟล์นี้หรือกับ agent ของโปรเจกต์ ให้ยึดไฟล์นี้และ agent ของโปรเจกต์
