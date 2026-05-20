# Speaker Notes — Banking-grade AI Engineering Demo

> **Mục đích:** Script cho từng slide — đọc trước, không đọc khi present.  
> **Thời lượng:** ~45 phút | **Audience:** Engineer, Tech Lead

---

## SLIDE 01 / 28 — Hero Cover

Giới thiệu tên, rồi vào thẳng:

> "Package này tên AI_SKILLS — một bộ governance cho GitHub Copilot dùng trong banking. Nó nằm trong `.github/`, không phải source code production. Hôm nay mình sẽ giải thích tại sao cần nó, cấu trúc bên trong là gì, và nó chạy thực tế ra sao."

---

## SLIDE 02 / 28 — Agenda

> "8 phần. Bối cảnh → AI Agent → Architecture → Demo Flow → Dev Value → Leader Value → Tool Landscape → KPI. Tổng 45 phút. Hỏi bất kỳ lúc nào."

---

## SLIDE 03 / 28 — Mục tiêu buổi demo

> "5 điểm mang về:
>
> 1. Tại sao Copilot mặc định chưa đủ cho banking
> 2. AI Agent khác chat/autocomplete thế nào
> 3. Package có gì: instructions, prompts, agents, skills, docs
> 4. Flow thực tế: Plan → Implement → Review → Test → Docs
> 5. Dev và tech lead được gì"

---

## SLIDE 04 / 28 — Section Break: Bối cảnh Banking

> "Phần 1 — Tại sao AI tự do chưa đủ cho banking."

---

## SLIDE 05 / 28 — Banking có yêu cầu khắt khe hơn

> "Banking khác web app thông thường ở 6 điểm:
>
> **PII & sensitive data** — PII là _Personally Identifiable Information_, tức dữ liệu có thể định danh một người cụ thể: số CMND, số tài khoản, số thẻ, tên + ngày sinh + địa chỉ kết hợp lại, số dư tài khoản.

Có 2 rủi ro thực tế:

- **Log leak** — dev vô tình `Console.WriteLine(user)` hay log toàn bộ request object, kết quả là số thẻ, số tài khoản nằm trong log file — bất kỳ ai đọc log đều thấy. Đây là vi phạm compliance.
- **AI prompt leak** — dev copy-paste một đoạn data thật từ production vào chat Copilot để hỏi "tại sao code này lỗi" — dữ liệu khách hàng thật đã rời khỏi hệ thống, đi vào model bên ngoài. Không được phép.

Rule của package: không đưa PII vào code, log, prompt, test data, hay commit.

Vi phạm rule này có hậu quả thực tế ở 3 tầng:

- **Compliance** — ngân hàng chịu sự giám sát của NHNN và các quy định bảo vệ dữ liệu (tương đương GDPR). Để lộ PII của khách hàng là vi phạm pháp lý — có thể bị phạt tiền, bị yêu cầu báo cáo sự cố, bị kiểm toán.
- **Security incident** — số thẻ, số tài khoản trong log = attacker đọc được nếu log bị leak hoặc access control lỏng. Một incident như vậy có thể ảnh hưởng hàng nghìn khách hàng.
- **Git history không xóa được** — nếu PII đã vào commit, dù xóa file sau thì vẫn còn trong lịch sử Git. Phải force-push rewrite history, notify toàn team, scan lại toàn bộ repo — rất tốn công.
  > **Business logic phức tạp** — tiền, hạn mức, giao dịch, đối soát, reversal. Sai logic = sai tiền, không phải sai UI.
  >
  > **Auditability** — mọi thay đổi phải traceable và rollback được. Không chỉ Git blame — phải có lý do tại sao thay đổi.
  >
  > **Security boundary** — auth/authz, least privilege, encryption. Thiếu một tầng là lỗ hổng thật.
  >
  > **Data integrity** — cần giải thích kỹ hơn ở đây:"

**► Giải thích Idempotency:**

> "**Idempotency** nghĩa là gọi cùng một request nhiều lần thì kết quả phải giống nhau — không tạo ra side effect thêm. Ví dụ: user bấm 'chuyển tiền' 2 lần do mạng chậm, hệ thống chỉ được xử lý 1 lần. Banking bắt buộc phải có cơ chế này ở mọi write operation."

**► Giải thích Concurrency:**

> "**Concurrency** là tình huống nhiều request cùng chạy song song trên cùng một dữ liệu. Ví dụ: 2 thiết bị của cùng một khách hàng cùng lúc gửi yêu cầu rút tiền — nếu không có lock hoặc optimistic concurrency control, số dư có thể bị trừ sai. Đây là race condition — thường chỉ xảy ra trên production khi tải cao."

> "**Codebase legacy** — có pattern và component đã được approve nội bộ. AI không được tự tạo duplicate."

**Key:** Code đúng cú pháp chưa đủ — phải đúng chuẩn banking.

---

## SLIDE 06 / 28 — AI code nhanh nhưng dễ sai chuẩn

> "7 vấn đề thực tế khi dùng AI không có guardrails:
>
> Tạo service/helper mới dù codebase đã có component chuẩn → duplicate, tech debt.  
> Tự thêm package ngoài danh sách approved → reviewer phải reject.  
> Bỏ qua auth check, idempotency, concurrency guard, audit log — AI không biết rule nội bộ của team.  
> Log nhầm PII, token — rủi ro compliance, không phải lỗi nhỏ.  
> Refactor quá rộng — blast radius không kiểm soát được.  
> Không update docs, không có rollback plan.  
> Output 'Done' nhưng chưa compile, chưa chạy test."

**Key:** AI nguy hiểm không phải vì code dở — mà vì code nhanh nhưng không bị ràng buộc bởi rule nội bộ.

---

## SLIDE 07 / 28 — Giải pháp: 5-layer + Governance

> "Stack AI có 5 layer:  
> ① Model — Claude, GPT, Gemini  
> ② Context Engine — RAG, indexing  
> ③ Tool/Action — file, terminal, test  
> ④ Apply/Diff — patch, branch, PR  
> ⑤ Governance — rule, plan, evidence, audit, rollback
>
> Tất cả tool trên thị trường đang cạnh tranh ở layer 1-4. Layer 5 thì **không tool nào tự biết** rule banking của team bạn.
>
> AI_SKILLS xây layer 5 đó — bỏ vào `.github/`, ép Copilot làm đúng chuẩn banking."

---

## SLIDE 08 / 28 — Section Break: AI Agent là gì?

> "Phần 2 — AI Agent. Từ 'trả lời câu hỏi' đến 'hoàn thành workflow có kiểm soát'."

---

## SLIDE 09 / 28 — AI Agent làm việc theo goal & workflow

> "Hai chế độ khác nhau hoàn toàn:
>
> **Chat/Autocomplete** — hỏi một câu, trả lời một câu. Không có context dài, không biết rule nội bộ, output mỗi lần một khác.
>
> **Agent Mode** — nhận goal, tự lập plan, đọc codebase, sửa nhiều file, chạy test, tuân theo rule, để lại evidence và audit trail.
>
> Trong banking: Agent phải phân tích impact, nêu risk, chờ developer approve — rồi mới implement. Không sửa ngay."

---

## SLIDE 10 / 28 — Giao workflow, không chỉ giao câu lệnh rời rạc

> "Thay vì 'write this function', giao cả workflow:
>
> **Analyze → Plan → Implement → Review → Test → Docs**
>
> 3 nguyên tắc:  
> **Analyze trước — code sau:** đọc codebase, trace flow, hiểu blast radius.  
> **Plan có evidence:** affected files, business flow, security risk, rollback, verification — dev approve xong mới làm.  
> **Done = có chứng minh:** compile, lint, test, docs — hoặc ghi rõ lý do chưa chạy được."

**Key:** Token rẻ hơn incident. Thêm context ở đầu vào để đổi lấy output ổn định.

---

## SLIDE 11 / 28 — Section Break: Project Architecture

> "Phần 3 — Instructions, Prompts, Agents, Skills, Docs."

---

## SLIDE 12 / 28 — Package map: 5 lớp tương hỗ

> "Toàn bộ package trong `.github/` — standalone, copy vào repo nào cũng được.
>
> **copilot-instructions.md** — luật nền, mọi Copilot session đều load.  
> **agents/** — 9 vai: Planner, Analyst, Reviewer, Security, Tester, Debugger, Docs, Researcher, Architect.  
> **prompts/** — 21 file: plan, implement, review, test, docs, fix, explain...  
> **skills/** — 15 năng lực domain: banking-grade, secure-code, db-integrity...  
> **docs/ + copilot/** — knowledge base, playbook, changelog — context cho AI đọc.  
> **hooks/ + scripts/** — pre-push governance check."

---

## SLIDE 13 / 28 — copilot-instructions.md — luật nền toàn repo

> "File này là rule nền — mọi Copilot session load file này trước.
>
> 8 rule quan trọng nhất:  
> **Reference-first** — có code cũ hoặc diff thì đọc trước.  
> **System-analysis first** — map architecture, blast radius trước khi solutioning.  
> **Blocked-rules first** — `blocked-rules.md` là priority cao nhất, không được vi phạm.  
> **Component-first** — tìm component có sẵn trước khi tạo mới.  
> **Plan + approval** — plan xong, dev approve rồi mới implement.  
> **No silent code** — phải nêu affected files, risk, rollback.  
> **Evidence required** — không claim 'done' khi chưa compile/test.  
> **Banking data safety** — không expose PII, secrets, card/account data."

**Key:** Rule này ép Copilot hoạt động như senior engineer trong regulated environment.

---

## SLIDE 14 / 28 — Agents: 9 vai chuyên môn

> "9 agent, mỗi agent 1 vai — như một engineering team nhỏ:
>
> **Planner** — lập plan, scope, risk, rollback. Dùng đầu tiên khi bắt đầu feature.  
> **System Analyst** — trace flow, data contract, blast radius. Dùng trước khi sửa.  
> **Code Reviewer** — severity-ranked findings, business logic, security. Dùng trước PR.  
> **Security Reviewer** — PII, auth/authz, secrets, data integrity.  
> **Tester** — test strategy, missing cases, banking-specific risk.  
> **Debugger** — root cause analysis, không fix mò.  
> **Docs Manager** — sync knowledge base sau mỗi thay đổi.  
> **Researcher** — deep research, decision support.  
> **Research Architect** — architecture comparison, tradeoff."

Không cần dùng hết. Tùy task chọn agent phù hợp.

---

## SLIDE 15 / 28 — Prompts · Skills · Docs

> "3 thành phần còn lại:
>
> **Prompts — 21 files:** `/plan`, `/implement`, `/review`, `/line-review`, `/fix`, `/test`, `/docs-update`, `/git`, `/explain`, `/ask`... Dev không tự nghĩ prompt — dùng prompt có sẵn, output nhất quán.
>
> **Skills — 15 năng lực:** Banking Grade Engineering, Secure Code Review, Database Data Integrity, Business Logic Analysis, Dotnet Testing, Backend API Governance, Root Cause Debugging... Agent load skill phù hợp để có domain knowledge sâu hơn.
>
> **Docs:** architecture guideline, security rule, workflow playbook, agent catalog, changelog, decision log."

**Key:** Docs tốt → AI output tốt hơn. Đây là docs cho AI đọc, không phải cho người đọc.

---

## SLIDE 16 / 28 — Section Break: Demo Flow

> "Phần 4 — Demo Flow thực tế. Plan → Implement → Review → Test → Docs."

_Mở VS Code nếu demo live._

---

## SLIDE 17 / 28 — Demo Flow Overview

> "Scenario: task 'update API customer limit'. AI không sửa ngay — phải đi qua 5 bước:
>
> **PLAN** — impact analysis, affected files, security risk, rollback.  
> **IMPLEMENT** — coded theo plan đã approve.  
> **REVIEW** — banking-grade, blocking issues first.  
> **TEST** — idempotency, concurrency, edge cases.  
> **DOCS** — update đi kèm, không để sau.
>
> Mỗi bước có output cụ thể. Không phải viết code rồi xong."

---

## SLIDE 18 / 28 — Step 1: Plan

> "Prompt mở đầu: _'Analyze this requirement based on our banking rules. Do not implement yet.'_
>
> 'Do not implement yet' ép AI phải phân tích trước, không nhảy vào code ngay.
>
> Plan output phải có 7 thứ:  
> **Affected files** — file nào cần thay đổi.  
> **Business flow** — luồng nghiệp vụ bị ảnh hưởng.  
> **Validation rules** — data constraints cần enforce.  
> **Security & privacy risk** — PII, auth, secrets.  
> **Test cases outline** — happy path, edge case, banking risk.  
> **Docs impact** — tài liệu nào cần update.  
> **Rollback strategy** — undo thế nào nếu có sự cố.
>
> AI output plan xong — đứng chờ. Không implement gì cho đến khi developer approve."

**Key:** Banking cần impact analysis trước khi chạm vào source code.

---

## SLIDE 19 / 28 — Steps 2-5: Implement · Review · Test · Docs

> "Sau khi plan được approve:
>
> **IMPLEMENT** — theo đúng plan, không đổi ngoài scope, đúng convention, có validation + audit log + data safety. Giải thích từng file đã sửa.
>
> **REVIEW** — AI tự review lại. Findings sắp xếp theo severity. Blocking issue xử lý trước. Output là danh sách required fixes.
>
> **TEST** — không chỉ happy path. Bắt buộc có:
>
> - Validation cases
> - Permission boundary
> - Edge cases
> - **Idempotency check** — gọi cùng request 2 lần có tạo ra duplicate không
> - **Concurrency risk** — 2 request song song trên cùng data có race condition không
>
> **DOCS** — update business flow, API contract, validation rules. Ghi 'N/A + lý do' nếu không cần."

**Key:** AI không thay được human reviewer — nhưng dev tự chuẩn bị PR kỹ hơn trước khi gửi.

---

## SLIDE 20 / 28 — Section Break: Giá trị thực tế

> "Phần 5 — Giá trị thực tế cho Developer và Tech Lead."

---

## SLIDE 21 / 28 — Freestyle AI vs Governed AI

> "Cùng task: 'Update API customer limit'.
>
> **Freestyle:**  
> Tạo controller mới, bỏ qua existing pattern.  
> Không check permission, không audit log.  
> Không xử lý concurrency — race condition tiềm ẩn.  
> Không update docs. Output mỗi lần khác nhau.  
> Senior reviewer phải bắt lỗi từ đầu.
>
> **AI_SKILLS:**  
> Đọc codebase, tìm existing component trước.  
> Plan có affected files, security risk, rollback.  
> Implement đúng convention, có validation và audit log.  
> Tự review trước khi tạo PR.  
> Test coverage gồm idempotency và concurrency.  
> Docs và evidence đi kèm."

**Key:** AI_SKILLS không làm dev bị kiểm soát nhiều hơn — nó giúp dev ít bị review reject hơn.

---

## SLIDE 22 / 28 — Section Break: Leader Value

> "Phần 6 — Giá trị cho Tech Lead và quản lý."

---

## SLIDE 23 / 28 — Giá trị cho Dev và Leader

> "**Developer hằng ngày:**  
> Có prompt chuẩn sẵn — không tự nghĩ từ đầu.  
> Checklist rõ cho từng task.  
> AI nhắc component-first trước khi tạo mới.  
> PR kỹ hơn — ít bị reject.  
> New member onboard nhanh hơn.  
> Senior bớt thời gian review lỗi cơ bản.
>
> **Tech Lead / CTO / PM:**  
> Tận dụng license Copilot đã trả tiền.  
> Chuẩn hóa cách team dùng AI — không mỗi người một kiểu.  
> Giảm rủi ro AI sinh code sai banking standard.  
> Tăng chất lượng PR.  
> Giảm knowledge loss khi người cũ rời team.  
> Scale được sang nhiều repo."

**Key:** Đây là AI governance package — không phải bộ prompt cá nhân.

---

## SLIDE 24 / 28 — Section Break: So sánh & Landscape

> "Phần 7 — Tool landscape 2026."

---

## SLIDE 25 / 28 — AI Tool Landscape 2026

> "4 tool lớn đang có:
>
> **GitHub Copilot** — tích hợp VS Code/GitHub, có instructions/prompts/skills. Phù hợp nhất nếu công ty đã cấp license.  
> **Claude Code** — agentic coding mạnh, MCP rất mạnh. Cần license riêng.  
> **Cursor** — AI-first IDE, codebase indexing, agents. Nhược điểm: đổi IDE tốn adoption cost.  
> **OpenAI Codex** — multi-agent song song, sandbox, long-running tasks. Cần Codex plan riêng.
>
> AI_SKILLS không cạnh tranh với các tool này. Nó là governance layer áp lên bất kỳ tool nào. Tool đổi, governance vẫn còn.
>
> Hiện tại dùng Copilot vì công ty đã có license — không tốn thêm chi phí."

---

## SLIDE 26 / 28 — Section Break: KPI & Q&A

> "Phần cuối — KPI, Roadmap, Q&A."

---

## SLIDE 27 / 28 — KPIs đề xuất & Roadmap

> "6 KPI để đo:  
> **PR review findings** — số lỗi repeated trước/sau pilot. Giảm = tốt.  
> **Lead time** — từ ticket đến PR ready.  
> **Missing test/docs** — số PR bị comment thiếu.  
> **Onboarding speed** — dev mới dùng explain/analyze prompts hiểu nhanh hơn.  
> **Risk caught early** — issue phát hiện sớm qua security/review prompt.  
> **AI adoption quality** — số dev dùng prompt chuẩn thay vì prompt tự do.
>
> Roadmap 3 phase:  
> **Phase 1 — Adoption:** README, quickstart, 5 prompt hằng ngày, PR checklist.  
> **Phase 2 — Mapping:** map rule theo architecture thật, approved components list, blocked patterns.  
> **Phase 3 — Scale:** PR template, risk assessment, pilot dashboard, multi-repo."

Bắt đầu từ Phase 1 là đủ.

---

## SLIDE 28 / 28 — Q&A / Closing

> "5 điểm mang về:
>
> 1. Tool nào cũng đủ mạnh — khác biệt là ai có guardrails tốt hơn
> 2. AI_SKILLS = governance layer: Instructions + Prompts + Agents + Skills + Docs
> 3. Nhanh hơn nhưng vẫn có rule, review, test, docs, audit trail
> 4. Tận dụng Copilot license sẵn — không tốn thêm
> 5. Rule banking phải thuộc về team, không phụ thuộc tool vendor
>
> Đây không phải project prompt cá nhân. Đây là AI engineering process cho banking — có thể review, improve và scale."

Mở Q&A.

---

## Câu hỏi thường gặp

**Q: Có bắt buộc dùng không?**  
Hiện tại khuyến nghị. Phase 3 sẽ có pre-push hook để enforce chính thức.

**Q: Dev bỏ qua rule thì sao?**  
Không có block hoàn toàn. Có pre-push governance check script — warn hoặc block trước khi push. Human review là bước quyết định cuối.

**Q: Cần đổi IDE hay cài thêm gì không?**  
Không. Chạy trong VS Code + Copilot hiện tại. Copy `.github/` vào repo là xong.

**Q: Phù hợp với project cụ thể không?**  
Package thiết kế standalone. Phase 2 sẽ customize rule theo architecture thật của từng project.

**Q: Copilot có đọc hết `.github/` không?**  
`copilot-instructions.md` load tự động. Prompts, agents, skills phải reference cụ thể trong chat — AI không tự load tất cả.

**Q: Sao không dùng Cursor hay Claude Code?**  
AI_SKILLS thiết kế tool-agnostic. Chuyển tool sau vẫn dùng được rule này. Copilot hợp lý hiện tại vì không tốn thêm chi phí.

**Q: Idempotency và concurrency AI có tự check không?**  
Có — nếu load đúng skill và prompt. `banking-grade-engineering` skill và `/test` prompt đều có checklist idempotency và concurrency. AI sẽ flag nếu thiếu, nhưng dev vẫn phải verify output.

---

## Timing guide

| Phần                          | Slides | Thời gian    |
| ----------------------------- | ------ | ------------ |
| Opening + Agenda + Mục tiêu   | 01–03  | 3 phút       |
| Bối cảnh Banking              | 04–07  | 8 phút       |
| AI Agent                      | 08–10  | 5 phút       |
| Architecture                  | 11–15  | 8 phút       |
| Demo Flow                     | 16–19  | 10 phút      |
| Giá trị + So sánh + Landscape | 20–25  | 6 phút       |
| KPI + Roadmap + Closing       | 26–28  | 5 phút       |
| Q&A buffer                    | —      | 5 phút       |
| **Tổng**                      |        | **~45 phút** |
