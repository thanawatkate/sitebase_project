# คู่มือใช้งาน Agent ทีมพัฒนา

ทีม agent ในโปรเจกต์นี้ช่วยพาฟีเจอร์จากไอเดียไปถึง production
ไฟล์นิยามของแต่ละตัวอยู่ใน `.claude/agents/`

## ทีมมีใครบ้าง

| Agent | หน้าที่ | ส่งมอบอะไร | แก้โค้ดได้ไหม | โมเดล |
|---|---|---|---|---|
| `lead` | คุมงานทั้งหมด สั่งงานตัวอื่นตามลำดับ | สถานะงาน + % เสร็จ/ค้าง | แก้เล็กน้อยเท่านั้น | opus |
| `sa` | วิเคราะห์ความต้องการ | spec, API contract, acceptance criteria, task breakdown | ไม่ได้ | opus |
| `ux-designer` | ออกแบบ UX/UI แบบที่คนออกแบบ | wireframe, states, ข้อความบนหน้าจอ, tokens, a11y | ไม่ได้ | opus |
| `coder-backend` | API, DB, migration, business logic | โค้ด backend | ได้ (เฉพาะ backend) | sonnet |
| `coder-frontend` | หน้าจอ, component, state | โค้ด frontend ตาม spec ของ ux-designer | ได้ (เฉพาะ frontend) | sonnet |
| `tester` | เขียนและรันเทสต์ | ผล pass/fail + จุดที่พัง | ได้แค่ไฟล์เทสต์ | sonnet |
| `reviewer` | ตรวจ diff ก่อน merge | รายการปัญหา + ตัดสินว่า SHIP / FIX FIRST | ไม่ได้ | opus |
| `devops` | Docker, CI, env, release | checklist production + คำสั่ง release/rollback | ได้ (เฉพาะ build/CI/config) | sonnet |

## ลำดับงาน

```
ไอเดีย → sa → ux-designer → coder-backend ┐
                            coder-frontend ┘ → tester → reviewer → devops → production
```

lead จะข้ามขั้นที่ไม่จำเป็นเอง เช่น
- บั๊กเล็ก (แก้ไม่เกิน ~3 ไฟล์ และรู้สาเหตุชัด) จะไม่ผ่าน `sa`
- งานที่ไม่แตะหน้าจอ จะไม่ผ่าน `ux-designer`
- `devops` จะถูกเรียกเฉพาะตอนสั่ง release หรือเมื่องานแตะ build/CI/env/migration
- ถ้า reviewer ตีกลับ จะส่งให้ coder แก้ได้สูงสุด 2 รอบ เกินกว่านั้นจะถามคุณ

## วิธีใช้

### แบบที่ 1: ให้ lead คุมทั้งหมด (แนะนำสำหรับฟีเจอร์ใหม่)

```bash
claude --agent lead
```

แล้วพิมพ์สิ่งที่ต้องการ เช่น

```
เพิ่มระบบรีเซ็ตรหัสผ่านทางอีเมลใน sitebase ทั้ง backend และ webapp
```

lead จะวางแผน สั่ง agent แต่ละตัว และรายงานความคืบหน้าเป็น % ให้
ต้องรันผ่าน `--agent` แบบนี้เท่านั้น เพราะ subagent สั่ง subagent ต่อไม่ได้

### แบบที่ 2: เรียกทีละตัว (งานเล็กหรืออยากคุมเอง)

ใน Claude Code เซสชันปกติ พิมพ์ชื่อ agent ในคำสั่งได้เลย

```
ใช้ sa วิเคราะห์ฟีเจอร์ export รายงานเป็น CSV
ใช้ ux-designer ออกแบบหน้า dashboard ของ cookebannersystem
ใช้ coder-backend เพิ่ม endpoint GET /api/reports/export
ใช้ tester รันเทสต์ของ sitebase/backend
ใช้ reviewer ตรวจ diff ปัจจุบัน
ใช้ devops เตรียม checklist ก่อน deploy
```

## ตัวอย่างคำสั่งที่ได้ผลดี

สั่งให้ชัดตั้งแต่แรก จะได้ไม่เปลือง token กับการถามกลับไปมา

| ไม่ดี | ดี |
|---|---|
| ทำหน้า login ให้หน่อย | ใช้ ux-designer ออกแบบหน้า login ของ sitebase/webapp รองรับ email + Google, มี state ลืมรหัสผ่าน |
| แก้บั๊ก | ปุ่มบันทึกในหน้า board (sitebase/webapp) กดแล้วไม่ปิด modal เมื่อ API ตอบ 200 |
| ตรวจโค้ด | ใช้ reviewer ตรวจ branch feature/export เทียบกับ main |

ใส่ให้ครบ 3 อย่าง:
1. **อยู่ที่ไหน**: submodule หรือ path เช่น `sitebase/webapp`
2. **ต้องการอะไร**: ผลลัพธ์ที่คาดหวัง
3. **เสร็จแล้วรู้ได้ยังไง**: เงื่อนไขที่ถือว่าผ่าน

## เคล็ดลับประหยัด token

- **เปิดเซสชันใหม่ต่อหนึ่งฟีเจอร์** อย่าใช้เซสชันเดียวลากยาวหลายเรื่อง
- **งานเล็กไม่ต้องใช้ lead** เรียก coder ตรงๆ ถูกกว่า
- **อย่าแปะโค้ดทั้งไฟล์ลงแชท** บอกแค่ path ให้ agent ไปอ่านเอง
- **เก็บ spec ไว้ใช้ซ้ำ** สั่ง `sa` หรือ `ux-designer` ให้เขียน spec ลงไฟล์ (เช่น `docs/specs/<feature>.md`) แล้วสั่ง coder ให้อ่านไฟล์นั้น ไม่ต้องให้วิเคราะห์ใหม่
- **ข้าม ux-designer ได้** ถ้าแค่เปลี่ยนข้อความหรือแก้บั๊กเล็กบนหน้าจอเดิม

## มาตรฐาน UX/UI

`ux-designer` และ `coder-frontend` ถูกตั้งให้ออกแบบแบบคนออกแบบ ไม่ใช่หน้าตาแบบที่ AI ชอบทำ

**สิ่งที่จะไม่เห็น:** gradient ม่วงน้ำเงิน, glassmorphism, emoji แทนไอคอน, hero กลางจอ + การ์ด 3 ใบ, คำโฆษณาลอยๆ อย่าง "Seamless" หรือ "Elevate", Lorem ipsum

**สิ่งที่จะได้:**
- หนึ่งหน้ามี action หลักอย่างเดียว
- ใช้สีน้อย ให้สีสื่อความหมาย
- ใช้ component และ token ที่โปรเจกต์มีอยู่แล้ว
- มีครบทุก state: loading, empty, error, ข้อความยาวล้น
- ผ่าน a11y พื้นฐาน: contrast ≥ 4.5:1, ปุ่มกดได้ ≥ 44px, มี focus ring

ถ้าผลงานยังดูเหมือน AI ทำ ให้สั่ง `ใช้ ux-designer critique หน้า <path>` เพื่อหาจุดที่ต้องแก้

## ความปลอดภัย

agent จะ **ไม่ทำเอง** ถ้าคุณยังไม่อนุญาต:
- commit / push
- deploy
- รัน migration บน environment ที่ใช้ร่วมกัน
- แตะ secret จริง

`devops` จะเตรียมคำสั่ง release และ rollback ไว้ให้ คุณเป็นคนรันหรือกดอนุญาตเอง

## ปรับแต่ง agent

แก้ไฟล์ใน `.claude/agents/<ชื่อ>.md` ได้โดยตรง
- `description` ใช้ตัดสินว่าเมื่อไหร่จะเรียก agent ตัวนี้
- `tools` คือเครื่องมือที่อนุญาตให้ใช้
- `model` เลือกได้ `opus` / `sonnet` / `haiku` (ถ้าอยากประหยัดขึ้น เปลี่ยน `tester` หรือ `devops` เป็น `haiku`)
- เนื้อหาใต้ frontmatter คือคำสั่งที่ agent ทำตาม

แก้แล้วต้องเปิดเซสชัน Claude Code ใหม่ถึงจะมีผล

## แก้ปัญหาเบื้องต้น

| อาการ | วิธีแก้ |
|---|---|
| lead ไม่สั่งงาน agent อื่น | ตรวจว่าเปิดด้วย `claude --agent lead` ไม่ใช่เรียกเป็น subagent |
| เรียกชื่อ agent แล้วไม่ทำงาน | เปิดเซสชันใหม่ หรือดูว่าชื่อตรงกับ `name:` ในไฟล์ |
| coder แก้โค้ดนอกขอบเขตของตัวเอง | ระบุ path ในคำสั่งให้ชัด |
| เปลือง token มาก | ดูหัวข้อ "เคล็ดลับประหยัด token" ด้านบน |
