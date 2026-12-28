# 삼쩜삼

삼쩜삼은 순발력, 기억력, 집중력을 시험하는 10종 미니게임 모음입니다. Godot 4.5로 제작했습니다.

매번 게임을 시작할 때마다 10개 종목이 무작위 순서로 등장합니다. 제한시간 안에 성공하면 1점, 실패하거나 시간이 초과되면 0점을 받습니다. 모든 라운드가 끝나면 최종 점수와 종목별 결과를 확인할 수 있습니다. 최고 점수는 10점입니다.

## 다운로드 및 실행

**[삼쩜삼 EXE 다운로드 (Windows 64비트)](https://github.com/Songzyu/samjjeomsam-godot/releases/latest/download/Samjjeomsam-Windows-x86_64.exe)**

1. 위 링크를 클릭하여 `Samjjeomsam-Windows-x86_64.exe`를 다운로드합니다.
2. 다운로드한 EXE 파일을 더블클릭합니다.
3. 게임 화면에서 **게임 시작**을 누릅니다.

Godot 설치, 압축 해제, GitHub 로그인이 필요 없습니다.

[GitHub Releases에서 배포 버전 확인](https://github.com/Songzyu/samjjeomsam-godot/releases)

## 미니게임 소개

| 종목 | 성공 조건 | 제한시간 |
| --- | --- | --- |
| 원 멈추기 | 움직이는 원을 빈 원 안에 멈추기 | 8초 |
| 숫자 카드 | 1부터 9까지 순서대로 누르기 | 12초 |
| 풍선과 폭탄 | 풍선 10개를 클릭하고 종료까지 폭탄 전부 피하기. 좌우 방향키 또는 A/D로 이동 | 16초 |
| 같은 단어 | 제시된 단어와 일치하는 카드 찾기 | 8초 |
| 컵 섞기 | 점수가 든 컵을 확인하고 10초간 섞인 뒤 맞히기 | 선택 6초 |
| 불빛 순서 | 불빛 5개가 켜진 순서대로 누르기 | 재현 8초 |
| 다른 색 | 색이 다른 칸 하나 찾기 | 7초 |
| 가위바위보 | 화면에 무작위로 제시된 상대 손을 이기는 손 고르기 | 4초 |
| 숫자 짝 | 같은 숫자가 적힌 두 카드 찾기 | 10초 |
| 2.026초 | 시작 후 정확히 2.026초에 멈추기. 버튼 또는 스페이스바 사용 | 라운드 10초 |

타이머는 밀리초 단위로 표시하며 판정에도 같은 단위를 사용합니다.

## 실제 게임 화면

### 게임 시작 화면

![삼쩜삼 게임 시작 화면](docs/screenshots/00-home.png)

### 미니게임 10종

| 원 멈추기 | 숫자 카드 |
| --- | --- |
| ![원 멈추기 플레이 화면](docs/screenshots/01-circle.png) | ![숫자 카드 플레이 화면](docs/screenshots/02-number-cards.png) |
| **풍선과 폭탄** | **같은 단어** |
| ![풍선 터뜨리기와 폭탄 피하기 플레이 화면](docs/screenshots/03-balloons-bombs.png) | ![같은 단어 찾기 플레이 화면](docs/screenshots/04-word-match.png) |
| **컵 섞기** | **불빛 순서** |
| ![컵에 숨겨진 별을 확인하는 플레이 화면](docs/screenshots/05-cups.png) | ![불빛 순서를 기억하는 플레이 화면](docs/screenshots/06-memory-lights.png) |
| **다른 색** | **가위바위보** |
| ![다른 색깔 찾기 플레이 화면](docs/screenshots/07-odd-color.png) | ![가위바위보 플레이 화면](docs/screenshots/08-rock-paper-scissors.png) |
| **숫자 짝** | **2.026초** |
| ![같은 숫자 짝 찾기 플레이 화면](docs/screenshots/09-number-pair.png) | ![2.026초 타이머 플레이 화면](docs/screenshots/10-stopwatch.png) |

### 최종 결과 화면

10가지 미니게임이 모두 끝나면 최종 점수(10점 만점)와 각 종목의 성공 여부가 표시됩니다. **다시 시작**을 누르면 새로운 순서로 다시 도전할 수 있습니다.

![최종 점수 7점과 10가지 미니게임의 성공 및 실패 결과 화면](docs/screenshots/11-results.png)

## Godot 프로젝트 실행

소스 코드를 수정하거나 개발하려면 Godot 4.5에서 `project.godot`을 가져온 뒤 F5를 눌러 실행하세요.
