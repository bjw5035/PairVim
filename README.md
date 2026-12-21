# PairVim

[LazyVim](https://github.com/LazyVim/LazyVim) 기반의 개인 전용 Neovim 배포판입니다.

## 특징

- Claude Code / Codex를 에디터 옆 세로 분할 패널로 바로 사용 (`Space a a`로 선택, `Space a c` / `Space a x`로 각각 토글)
- 패널을 처음 열 때 이전 대화 히스토리가 있으면 이어서, 없으면 코드베이스 자동 분석/가이드 요청
- 새 머신에서 이 레포를 내려받아 nvim을 처음 실행하면 `codex`/`claude` CLI가 없을 경우 자동 설치
- 단축키 가이드(which-key) 상위 그룹명 한글화
- Neovim을 apt로 설치하지 않고, 소스를 받아 실행 파일 이름/버전 문구를 "pairvim"/"PairVim"으로 바꾼 뒤 직접 빌드 (`build-pairvim.sh`, `pairvim-rebrand.patch`)
- WSL에서 vi 시작하거나 Insert 모드에서 빠져나올 때 윈도우 IME를 자동으로 영문으로 전환 (`im-select.exe`, `terminal-setup.sh`가 설치)

## 이런 때 씁니다

| 하고 싶은 일 | 쓰는 방법 |
|---|---|
| 프로젝트 폴더(테라폼, 스크립트, 설정 파일 등)를 읽고 고치기 | 폴더에서 `pairvim .` → `Space e` 탐색기 → 파일 열기. 분할(`Space ]`)로 두 파일을 나란히 비교 |
| PairVim을 끄지 않고 다른 폴더로 옮기기 (AI 대화 유지) | `Space f d` 경로 입력(`Tab` 완성), 등록한 목록은 `Space f P`. Claude의 작업 폴더도 옮기려면 입력창에서 `/cd 경로` |
| 코드·설정이 무슨 뜻인지 AI에게 묻기 | `F2`로 Claude Code/Codex 패널을 열고 질문(에디터 옆에 계속 떠 있음) |
| 고친 뒤 바로 확인 | 파이썬이면 `F5`(또는 `Space t r`)로 바로 실행. `F7`(또는 `Space t t`)은 하단 셸을 열어 평소 명령을 실행. 테라폼이면 `Space t v`/`t f`/`t p` |
| 서버에 들어가 작업 | 하단 셸에서 `ssh ...` — 같은 터미널 안에서 에디터와 셸을 오갑니다 |
| 노트·문서(Markdown) 편집 | 노트 폴더에서 `pairvim .`, AI 패널에 "이 노트 정리해 줘" |
| 작업을 닫았다가 이어하기 | 그 폴더에서 인자 없이 `pairvim` → 시작 화면에서 `s`(세션 복원) — 마지막에 닫은 창·파일·탭이 복원됨 |

여러 PC(집, 회사, 맥북)에서 **같은 설정**을 쓰는 것이 목적입니다. 새 PC에서는 **설치** 절의 방법으로 한 번 설치하고, 이후 변경은 시작 화면의 `u`(PairVim 업데이트)로 받습니다.

처음에는 아래 키만 익히면 됩니다: `Space e`(탐색기), `Space f f`(파일 찾기), `Space /`(텍스트 검색), `Space ]`(분할), `Space \`(닫기), `Tab`(탭 이동), `F2`(AI 패널), `F7`(셸 패널). 나머지는 `Space`를 누르면 나오는 메뉴에서 찾습니다.

## 설치

### 상황별 선택

| 상황 | 방법 |
|---|---|
| 새 PC에서 터미널 환경(zsh·테마·tmux 등)과 PairVim을 한 번에 | 아래 **한 줄 설치** |
| 터미널 환경(프롬프트·색상)만 적용하거나 바꾸고 싶음 | 아래 **터미널 환경 설정** |
| 처음 설치 (Neovim 설정이 없음) | 아래 **빠른 설치** |
| 이미 LazyVim/Neovim 설정이 있음 (`~/.config/nvim` 존재) | 같은 **빠른 설치** — 설치 스크립트가 기존 설정을 이름 붙여 옮겨 두고(확인 후), 언제든 되돌릴 수 있음 |
| 맥북(macOS) | 아래 **macOS(맥북)에서 설치** |
| apt가 없는 그 밖의 환경 (Fedora 등) | 스크립트는 지원하지 않음. **수동 설치**를 참고해 직접 설치 |

### 한 줄 설치 (터미널 환경 + PairVim, Ubuntu/WSL)

```bash
bash -c "$(wget -qO- https://raw.githubusercontent.com/bjw5035/PairVim/main/bootstrap.sh)"
```

- git이 없으면 설치하고, 저장소를 받고(`~/pairvim-setup`, 이미 `~/.config/nvim`이 PairVim이면 그것을 사용), 터미널 환경 설정(`terminal-setup.sh`)과 PairVim 설치(`install.sh`)까지 이어서 실행합니다.
- 중간에 이런 것을 묻습니다. 모두 엔터만 누르면 기본값입니다.
  - PairVim(Neovim 직접 빌드, 수 분 걸림)도 설치할지 `[Y/n]`
  - 색상 테마 번호 (Catppuccin Mocha / Dracula / Nord / Tokyo Night / 건너뛰기)
  - 관리자 비밀번호 (패키지 설치·기본 쉘 변경이 필요할 때만, 시작 시점에 한 번)
  - 기본 쉘을 zsh로 바꿀지 `[Y/n]`
- 옵션은 뒤에 `_`를 붙여 이어 씁니다: `bash -c "$(wget -qO- URL)" _ --dry-run` (`--dry-run` 계획만 출력 / `--no-pairvim` PairVim 제외 / `--scheme=이름` 테마 직접 지정 / `--choose` 테마 메뉴 다시 / `--no-theme` / `--yes` 질문 모두 예)
- 끝나면 로그아웃 후 다시 로그인하거나 새 터미널을 엽니다.
- `wget ... | bash`처럼 파이프로 실행하면 키 입력을 받을 수 없어 질문 없이 기본값으로 진행되므로, 위의 `bash -c "$(...)"` 형식을 쓰세요.

### 터미널 환경 설정 (`terminal-setup.sh`)

한 줄 설치에 포함된 단계이며 단독으로도 실행할 수 있습니다. 여러 번 실행해도 안전하고(이미 적용된 것은 건너뜀), 바꾸기 전에 항상 백업합니다. 이미 Starship 등이 설정된 PC도 지원합니다(Starship 초기화 줄은 주석 처리만 하고 지우지 않음).

```bash
bash ~/pairvim-setup/terminal-setup.sh --dry-run   # 무엇을 바꿀지 미리 보기
bash ~/pairvim-setup/terminal-setup.sh             # 적용 (테마 메뉴가 뜸)
bash ~/pairvim-setup/terminal-setup.sh --rollback  # 백업으로 되돌리기
```

| 적용되는 것 | 내용 |
|---|---|
| 쉘 | zsh + Oh My Zsh, 기본 쉘을 zsh로 변경(확인 후) |
| 프롬프트 | `robbyrussell` 모양(`➜  폴더 git:(브랜치) ✗`)에 테마 색을 입힘 |
| 입력 구분 | zsh-syntax-highlighting(존재하는 명령 초록 굵게·옵션 주황·없는 명령 빨강)과 프롬프트 앞 빈 줄 |
| `ls` | `eza`(아이콘·색상, apt에 있을 때) + alias, `ls` 색상(LS_COLORS)을 테마 색으로 |
| 색상 테마 | WSL이면 Windows Terminal 색상 스킴(불투명 배경), 순수 Ubuntu면 GNOME Terminal 또는 Terminator 프로필 색 |
| Windows Terminal 보기 설정 | WSL이면 글꼴(JetBrainsMono NF 11), 스크롤 기록 50000줄, 여백, 커서 모양, 선택하면 복사, **반투명(아크릴) 끄기**(탭 줄·프로필 포함 — 원격 데스크톱에서 스크롤이 끊기는 원인). 단축키(Ctrl+←↑↓→ 창 이동, Ctrl+Alt+→/↓ 창 분할, Ctrl+[ ] 탭 전환, Ctrl+C/V 복사·붙여넣기, Ctrl+W 창 닫기 등)도 같이 맞춤 — 목록에 있는 키만 바꾸고 나머지 기존 설정(프로필 목록 등)은 건드리지 않음 |
| 폰트 | 순수 Ubuntu에서 JetBrainsMono Nerd Font 설치(체크섬 검증). WSL은 Windows에 직접 설치 |
| 설정 파일 | `dotfiles/tmux.conf`, `dotfiles/vimrc`를 `~/.tmux.conf`, `~/.vimrc`로 복사 |

- **옵션**: `--dry-run`, `--yes`(질문 모두 예), `--choose`(테마 메뉴 다시), `--scheme=dracula|nord|tokyonight|catppuccin`(메뉴 없이 지정, iTerm2-Color-Schemes 저장소의 스킴 이름도 가능), `--bg=#RRGGBB`(배경색만 지정, 기본 `#282828`), `--no-theme`, `--with-pairvim`, `--rollback`
- 고른 테마와 배경은 `~/.terminal-setup.conf`에 저장돼 다음 실행에서 유지됩니다.
- **백업**: `~/.zshrc.bak-<시각>`, `~/.tmux.conf.bak-<시각>`, Windows Terminal `settings.json.bak-<시각>`, Terminator `~/.config/terminator/config.bak-<시각>`. `--rollback`이 이 백업들로 되돌립니다.
- **Terminator**: GNOME Terminal 스키마가 없는 환경(Terminator 등 다른 VTE 터미널)에서는 `~/.config/terminator/config`의 프로필 색상을 직접 고칩니다(`python3-configobj` 필요, 보통 Terminator 설치 시 같이 들어옵니다).
- **아이콘이 네모로 보이면** 터미널 폰트를 Nerd Font(JetBrainsMono Nerd Font)로 지정하세요. 순수 Ubuntu는 터미널 프로필에서 글꼴을 직접 골라야 합니다.
- 이 저장소는 공개이므로 개인 서버 주소 같은 값은 넣지 않았습니다(필요한 alias는 `~/.zshrc`에 직접 추가).
- apt 기반이라 macOS에서는 쓰지 않습니다. **시험한 범위**: WSL Ubuntu에서 실제 적용, 빈 홈 폴더에서 처음부터 설치, 순수 Ubuntu 데스크탑에서 Terminator 색 변경. **시험하지 못한 것**: 순수 Ubuntu 데스크탑의 GNOME Terminal 색 변경·비밀번호 입력창·기본 쉘 변경, PairVim 빌드까지 한 번에 도는 전체 흐름.

### 빠른 설치 (처음이든 기존 설정이 있든 같은 방법)

```bash
git clone https://github.com/bjw5035/PairVim.git ~/pairvim-setup
bash ~/pairvim-setup/install.sh --dry-run    # (선택) 무엇을 할지 미리 보기. 아무것도 바꾸지 않음
bash ~/pairvim-setup/install.sh
```

- 저장소는 공개라 로그인 없이 `git clone`이 됩니다. (비공개로 되돌린 경우: 사용자 이름 + 개인 액세스 토큰. fine-grained 토큰은 Repository access에서 이 저장소를 선택하고 Contents를 Read-only로 줘야 하며, 비밀번호는 받지 않습니다.)
- `~/.config/nvim`에 **PairVim이 아닌 기존 설정**이 있으면, 옮길 목록을 보여 주고 `[y/N]`로 확인한 뒤 `nvim-old-<시각>` 이름으로 옮깁니다.
  - 옮기는 것: 설정(`~/.config/nvim`), 플러그인(`~/.local/share/nvim/lazy`), 상태(`~/.local/state/nvim`), 캐시(`~/.cache/nvim`)
  - 옮기지 않는 것: `runtime`, `mason`(LSP 등 도구는 그대로 재사용)
  - `.git`이 있어도 원격 주소가 PairVim이 아니면 기존 설정으로 취급합니다.
- 이어서 (apt 기반 WSL/Ubuntu 기준):
  - git, curl, ripgrep, fd 같은 기본 도구 설치 (`sudo` 비밀번호 필요), Node 18 이상이 없으면 사용자 폴더에 자동 설치(위 **Ubuntu에서 설치할 때 알아 둘 것** 참고)
  - 받아 둔 클론을 `~/.config/nvim`으로 복제 (로그인을 다시 묻지 않음)
  - `neovim/neovim` 소스를 받아 `pairvim-rebrand.patch`를 적용(실행 파일 이름 `nvim`→`pairvim`, 버전 문구 `NVIM`→`PairVim`)하고 직접 빌드 — 몇 분 걸림. apt의 범용 Neovim과 따로 `~/.local/bin/pairvim`으로 설치되며 기존 `nvim` 바이너리는 건드리지 않음
  - codex/claude CLI를 sudo 없이 설치할 `~/.npm-global` 준비 (전역 `npm config`는 바꾸지 않음)
- 옵션: `--dry-run`(계획만 출력), `--yes`(확인 생략), `--rollback`(되돌리기), `--help`

설치 끝나면:

```bash
source ~/.zshrc   # bash면 ~/.bashrc, 또는 새 터미널 열기
pairvim --version | head -1   # "PairVim ..." 이 보이면 정상
pairvim
```

처음 실행하면 lazy.nvim이 플러그인을 설치하고, `codex`/`claude` CLI가 없으면 자동 설치됩니다(이미 있으면 건너뜀). 메시지 다 지나갈 때까지 기다렸다가 아무 키나 누르면 끝. 두 CLI의 로그인은 직접 합니다.

> **주의**: AI 패널(`Space a a`)을 처음 열면 열린 폴더의 "코드베이스 분석" 요청이 자동 실행됩니다. 민감한 자료가 있는 폴더에서는 처음 열지 마세요(빈 폴더에서 먼저 시험).

### Ubuntu에서 설치할 때 알아 둘 것

- **Node 는 설치 스크립트가 알아서 챙깁니다.** Claude CLI 설치에 Node 18 이상이 필요한데, 없거나 낮으면(예: Ubuntu 22.04 의 apt 는 12버전) nodejs.org 공식 배포 파일(LTS 22.x)을 받아 **sudo 없이** `~/.local/node`에 설치합니다. sha256 해시를 검증하고, 맞지 않으면 설치하지 않으며, 이미 18 이상이면 건너뜁니다. 기존에 깔린 Node 는 건드리지 않고 PATH 만 앞에 둡니다(`~/.zshrc`/`~/.bashrc`에 한 줄 추가). nodejs.org 에 접속할 수 없으면(회사망 등) apt 로 대신 설치를 시도합니다. 다른 버전을 원하면 `NODE_MAJOR=24 bash ~/pairvim-setup/install.sh`.
- 데스크탑 Ubuntu, 서버, WSL 모두 같은 방법입니다. CPU가 arm64(예: Apple Silicon 위의 Ubuntu VM)여도 소스 빌드라 동작해야 하지만, 빌드가 오래 걸립니다(arm64는 시험하지 못했습니다).
- 터미널 폰트를 **Nerd Font**로 지정하세요(아이콘이 깨집니다).

### macOS(맥북)에서 설치

`install.sh`는 apt 기반이라 macOS에서는 쓰지 않고, [Homebrew](https://brew.sh)로 직접 설치합니다. **macOS에서는 시험하지 못했습니다**(Ubuntu/WSL에서만 시험). 막히면 출력과 함께 알려 주세요.

```bash
# 1) 도구 설치
brew install git cmake ninja gettext curl pkg-config node ripgrep fd

# 2) 설정 받기 (~/.config/nvim 이 이미 있으면 먼저 옮겨 두세요: mv ~/.config/nvim ~/.config/nvim-old)
git clone https://github.com/bjw5035/PairVim.git ~/.config/nvim

# 3) pairvim 빌드 (몇 분 걸림, 결과는 ~/.local/bin/pairvim)
bash ~/.config/nvim/build-pairvim.sh

# 4) PATH 추가(없다면) 후 새 터미널에서 실행
echo 'export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$PATH"' >> ~/.zshrc
pairvim --version | head -1
pairvim
```

- Claude/Codex CLI는 처음 켤 때 `~/.npm-global`에 자동 설치됩니다(`node`/`npm` 필요, 로그인은 직접).
- 터미널 앱(Terminal, iTerm2 등)의 폰트를 **Nerd Font**로 지정하세요. 클립보드는 macOS 기본(`pbcopy`)을 그대로 씁니다.
- **맥북 키보드의 함정**: `F2`/`F6`/`F7`/`F8`는 기본 설정에서 `Fn` 키를 함께 눌러야 합니다(또는 시스템 설정에서 "F1, F2 등의 키를 표준 기능 키로 사용"). 대신 같은 기능의 키가 있습니다: AI 패널 선택 `Space a a`, 셸 패널 `Space t t`, 터미널에서 노멀 모드로 나가기 `Ctrl-\` 다음 `Ctrl-n`.
- 업데이트는 시작 화면의 `u` 또는 `:Pair update`(아래 **업데이트**)로 Ubuntu와 같습니다. `pairvim-rebrand.patch`가 바뀐 경우에만 `rm ~/.local/bin/pairvim` 후 3)을 다시 실행하세요.

### 되돌리기

```bash
bash ~/.config/nvim/install.sh --rollback
```

- 마지막 백업 기록(`~/.config/.pairvim-last-backup`)을 읽어, **PairVim 쪽**(설정·플러그인·상태·캐시)을 지우고 옛 설정을 제자리로 복원합니다. 지우기 전에 확인을 받습니다.
- `pairvim` 실행 파일까지 지우려면: `rm -f ~/.local/bin/pairvim`
- 설치 후에는 그냥 `nvim`도 `~/.config/nvim`(PairVim 설정)을 읽습니다. 옛 설정을 따로 켜려면 `NVIM_APPNAME=nvim-old-<시각> nvim` (백업 이름은 설치 마지막에 출력됨)

### 업데이트

명령어 없이: nvim 시작 화면에서 **`u` (PairVim 업데이트)** 를 누릅니다. 켤 때 새 커밋이 있는지 조용히 확인해서, 있으면 항목에 `● 새 커밋 N개`가 붙습니다(네트워크가 안 되면 아무 말 없이 넘어감).
받은 뒤 플러그인을 `lazy-lock.json` 버전에 맞추고, 적용하려면 nvim 을 다시 켜라고 묻습니다.

nvim 안의 `:Pair` 명령도 같은 일을 합니다.

| 명령 | 동작 |
|---|---|
| `:Pair update` | 설정을 `git pull --ff-only` 로 받고 플러그인을 잠금 파일에 맞춤 |
| `:Pair check` | 새 커밋이 있는지만 확인(받지 않음) |
| `:Pair status` / `:Pair log` | 상태 / 최근 커밋 |
| `:Pair restore` | 플러그인을 잠금 파일에 맞춤(`:Lazy restore`) |
| `:Pair terminal` | 터미널 설정(`terminal-setup.sh`: zsh 색, Windows Terminal 색·커서·단축키)을 nvim 안의 터미널 창에서 실행 |
| `:Pair plugins` / `:Pair health` | 플러그인 화면(`:Lazy`) / 상태 점검 |

- 이 PC 에서 설정 파일을 고쳤으면 업데이트를 **중단**하고 어떤 파일인지 알려 줍니다(`lazy-lock.json` 만 바뀐 경우는 되돌리고 진행할지 묻습니다).
- 플러그인 버전은 저장소의 `lazy-lock.json` 이 정합니다. 각 PC 에서 `:Lazy update` 는 하지 않고, 올릴 때는 한 곳에서 업데이트·시험한 뒤 잠금 파일을 커밋합니다.
- 이번에 받은 커밋에 `terminal-setup.sh` 변경이 있으면 업데이트가 끝난 뒤 **터미널 설정도 지금 적용할지** 묻습니다(Yes 를 고르면 그 스크립트를 터미널 창에서 실행). 나중에 하려면 `:Pair terminal`. 묻지 않으려면 init 에 `vim.g.pairvim_terminal_prompt = false`.
- 터미널에서 직접 하려면: `git -C ~/.config/nvim pull --ff-only`

`pairvim-rebrand.patch`가 바뀐 경우에만 다시 빌드: `rm ~/.local/bin/pairvim && bash ~/.config/nvim/build-pairvim.sh`

### 문제 해결

- **`destination path '~/.config/nvim' already exists`**: 예전 안내(`~/.config/nvim`에 바로 클론)로 하면 기존 설정이 있을 때 실패합니다. 위 **빠른 설치**(`~/pairvim-setup`에 클론)를 쓰세요.
- **`패치 적용 실패 - neovim 소스 버전이 패치와 맞지 않습니다`**: 이미 쓰는 Neovim 버전(`nvim --version`)과 같은 태그로 맞춰 다시 실행합니다.
  ```bash
  rm -rf ~/.local/src/pairvim-neovim
  PAIRVIM_NVIM_REF=v0.12.6 bash ~/.config/nvim/build-pairvim.sh
  ```
- **`codex` 자동 설치 실패**: `npm`이 없거나 네트워크 문제입니다. 직접: `npm install -g --prefix ~/.npm-global @openai/codex`
- **클론에서 403/로그인 요구**: 저장소가 비공개로 바뀐 경우입니다. 위 토큰 설정(Only select repositories + Contents 읽기 전용)을 확인하세요.

### 수동 설치 (스크립트를 못 쓰거나 직접 하나씩 하고 싶을 때)

#### 1. 필수 프로그램 설치

| 프로그램 | 용도 | 설치 (Ubuntu/WSL 기준) |
|---|---|---|
| 빌드 도구 | pairvim(Neovim) 소스 빌드용 | `sudo apt install -y ninja-build gettext cmake unzip curl build-essential autoconf automake libtool-bin pkg-config` |
| git | 플러그인/레포 관리, 소스 클론 | `sudo apt install git` |
| node / npm | codex, claude CLI 설치용 | `sudo apt install nodejs npm` |
| ripgrep, fd-find | 파일/텍스트 검색 (Telescope 등) | `sudo apt install ripgrep fd-find` |
| 어떤 Nerd Font | 아이콘 깨짐 방지 (터미널 폰트로 지정) | [nerdfonts.com](https://www.nerdfonts.com/)에서 하나 받아서 터미널 설정에 적용 |

#### 2. 기존 설정 옮기기 (있을 때만)

```bash
ts=$(date +%Y%m%d%H%M%S); n=nvim-old-$ts
mv ~/.config/nvim ~/.config/$n
mkdir -p ~/.local/share/$n && mv ~/.local/share/nvim/lazy ~/.local/share/$n/lazy
mv ~/.local/state/nvim ~/.local/state/$n
mv ~/.cache/nvim ~/.cache/$n
echo $n > ~/.config/.pairvim-last-backup     # --rollback 이 이 기록을 씁니다
```

그 다음 이 레포를 그 자리에 클론:

```bash
git clone https://github.com/bjw5035/PairVim.git ~/.config/nvim
```

#### 3. pairvim 빌드 + 실행

```bash
bash ~/.config/nvim/build-pairvim.sh   # neovim 소스 클론 + 패치 + 빌드 (몇 분 소요)
pairvim
```

처음 실행하면 lazy.nvim이 플러그인을 설치하고, `codex`/`claude` CLI가 PATH에 없으면 `npm install -g --prefix ~/.npm-global`로 자동 설치를 시도합니다. `~/.npm-global/bin`을 PATH에 넣어 두세요:

```bash
echo 'export PATH="$HOME/.npm-global/bin:$PATH"' >> ~/.zshrc   # bash면 ~/.bashrc
```

## 단축키

| 키 | 동작 |
|---|---|
| `Space h` | 단축키 모음 (별도 창 없이 Space 메뉴 안에서 바로 고름: f=파일찾기, r=최근파일, g=검색, e=탐색기, t=다음탭, b=탭닫기, s=아래분할, v=오른쪽분할, x=분할닫기, c=코드액션, a=AI패널) |
| `F2` | Claude Code / Codex 패널 선택/토글 |
| `Space a c` | Claude Code 패널 토글 |
| `Space a x` | Codex 패널 토글 |
| `Ctrl+h/j/k/l` | 창 이동 (AI 패널 안에서도 동작) |
| `Tab` / `Shift+Tab` | 이 창의 다음/이전 탭 (탭은 분할 창마다 따로 있음, 마우스 클릭·✕도 됨) |
| `Space b d` | 이 창에서 탭 닫기 (다른 창에도 없으면 파일도 닫음) |
| `Space [` | 아래로 분할 |
| `Space ]` | 오른쪽으로 분할 (현재 파일은 새 창으로, 원래 창엔 다른 파일) |
| `Space \` | 분할 창 닫기(탭은 이웃 창으로 이동). 창이 하나면 현재 탭만 닫고, 마지막 파일이면 **종료하지 않고** 그 파일만 닫아 시작 화면을 보여 준 뒤 탐색기가 열려 있으면 그쪽으로 이동(저장 안 한 변경은 물어봄). nvim 종료는 시작 화면의 `q` 또는 `:qa` |
| `Space e` | 좌측 파일 탐색기 토글 |
| `F2` / `Space a a` | AI 패널 선택(Claude/Codex/Antigravity/Ollama). `Space a c`는 Claude, `Space a x`는 Codex, `Space a o`는 Ollama(`qwen3:8b` 대화, 없으면 설치된 모델 중 선택) 토글. 탐색기에 포커스가 있거나 파일 없이 켠 시작 화면에서도 열림 |
| `F6` | **AI 패널 닫기**(패널 안 입력 모드에서도 한 번에) |
| `F7` / `Space t t` | 하단 셸 패널 토글 (현재 파일 폴더에서 시작) |
| `F5` / `Space t r` | 현재 **파이썬 파일 실행**(아래 실행 패널, 저장 후 파일 폴더에서 `python3`). 패널에서 `input()`에 바로 입력, 끝나면 출력이 남고 `F5`로 다시 실행, `F8` 후 `q`로 닫기 |
| `Space t p` / `t v` / `t f` | terraform plan / validate / fmt (현재 파일 폴더) |
| (패널 안에서) `F8` | 터미널 노멀 모드로 빠져나가기 (`Esc`는 Claude/vi에 그대로 전달) |

맥북이면 `F2`/`F6`/`F7`/`F8` 대신 `Space a a` / `Space a c`(다시 눌러 닫기) / `Space t t` / `Ctrl-\ Ctrl-n` 를 쓰면 `Fn` 키가 필요 없습니다.

상태줄에는 `AWS_PROFILE`과 terraform 워크스페이스(`.terraform/environment`)가 표시됩니다. 인자 없이 `pairvim`을 켜면 시작 화면이 나오고, `s`(세션 복원)를 누르면 그 폴더에서 마지막에 닫은 창·파일·탭이 복원됩니다. 시작할 때 자동으로 복원하지는 않습니다(자동 복원은 설정에서 `vim.g.pairvim_auto_restore = true`).

`Space w` 그룹(분할/이동/창목록이 섞여있음)은 헷갈리니 그냥 안 쓰는 걸 추천.

## AI 패널을 안전하게 쓰기

Claude/Codex 패널은 내 권한으로 로컬 파일을 직접 읽고 고칩니다. 아래 세 가지를 지키세요.

1. **Git으로 관리되는 폴더에서만 실행**합니다. 잘못 고쳐도 `git diff`·`git restore`로 되돌릴 수 있어야 합니다.
2. **바뀐 내용(diff)을 직접 읽고 나서** 수락·커밋합니다. 편하다고 한꺼번에 승인하지 마세요.
3. **프롬프트에 API 키·토큰·비밀번호를 붙여 넣지 않습니다.** `.env` 같은 파일이 든 폴더에서는 특히 조심하세요.

## 내 PC에만 있는 설정(Git에 올리지 않음)

- **프로젝트 목록(`Space f P`)**: 회사·개인 폴더 경로는 공개 저장소에 두지 않습니다. `lua/config/projects_local.example.lua`를 `projects_local.lua`로 복사해서 고치면 목록에 더해집니다(이 파일은 `.gitignore`에 있어 올라가지 않습니다). 파일이 없으면 "PairVim 설정" 한 줄만 나옵니다.
- **lazygit(`Space g g`)**: `lazygit`이 설치돼 있을 때만 키가 생깁니다. 설치 스크립트는 기본으로 설치하지 않으며, `bash install.sh --with-lazygit`(또는 `sudo apt install lazygit`)을 쓰면 apt에 있는 경우 같이 설치합니다.
- **`sshgo`·`gitall`**: 저장소의 `dotfiles/sshgo.zsh`에는 공개용 예시 표만 있습니다. `terminal-setup.sh`가 이 블록을 `~/.zshrc`에 한 번 복사하므로, 내 PC의 실제 서버 별칭 표(`SSHGO_PROJECT`)와 `gitall`의 레포 목록(`GITALL_REPOS`, 기준 폴더 `GITALL_BASE`)은 `~/.zshrc`에서 고쳐 씁니다. 이미 적용된 PC는 이 저장소가 바뀌어도 영향이 없습니다.
- **tmux 패널 이동**: 접두키(`Ctrl+B`) 뒤 `h` `j` `k` `l`. 직전 창으로 가는 키는 `l` 대신 `L`입니다.

## 시험

- `bash tests/test_install.sh` — 설치 스크립트 시험(nvim 불필요, 홈 폴더를 건드리지 않음). `bootstrap.sh --dry-run`이 아무것도 설치·받지 않는지, lazygit 선택 설치, `tmux.conf` 키도 확인한다
- `nvim --headless -u NONE -l tests/test_pane_tabs.lua` — 창별 탭 단위 시험(플러그인 불필요)
- `nvim --headless -u NONE -l tests/test_projects.lua` — 프로젝트 목록(개인 파일 합치기·잘못된 항목 건너뛰기·코드에 회사 경로 없음) 시험
- `bash tests/test_e2e.sh` — 실제 nvim 을 가상 터미널에서 켜서 창 종류(파일·탐색기·Claude/셸 패널·분할) × 동작(분할·닫기·탭·창 이동·종료) 조합과 무작위 조합을 점검한다. 격리 폴더(`/tmp/pairvim-e2e`)에 플러그인을 설치해 쓰며 내 설정은 건드리지 않는다. 버그를 고칠 때는 여기에 재현 시나리오를 먼저 추가한다.
