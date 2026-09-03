# MacDrift: macOS Tahoe용 Wi-Fi MAC 주소 변경 도구

MacDrift는 macOS Tahoe용 무료 오픈 소스 Wi-Fi MAC 주소 변경 도구입니다. 터미널이나 로컬에서 빌드한 앱을 통해 MAC 주소를 무작위로 변경하거나 원하는 주소로 설정할 수 있습니다.

[English](README.md)

<p align="center">
  <img src="assets/macdrift-icon.png" width="160" height="160" alt="MacDrift 아이콘">
</p>

## 기능

- Wi-Fi 전원을 끄지 않고 현재 Wi-Fi 네트워크 연결만 해제합니다.
- 임의의 유니캐스트 MAC 주소 또는 직접 입력한 MAC 주소를 적용합니다.
- 현재 MAC 주소를 표시합니다.
- Mac을 재시동하여 macOS의 Private Wi-Fi Address 동작으로 복구합니다.

## 설치

### 설치 방법 1: 미리 빌드된 Release 사용(권장)

명령줄 도구 설치에는 Xcode 또는 Apple Command Line Tools가 필요하지 않습니다. 설치 마지막에 선택할 수 있는 원클릭 앱은 사용자 Mac에서 직접 빌드되므로 Apple Command Line Tools가 필요합니다.

```bash
curl -fsSL https://raw.githubusercontent.com/clusine/macdrift/main/install.sh | zsh
```

설치 마지막에 다음 질문이 나오면 `y`를 입력하여 원클릭 앱을 빌드하고
설치할 수 있습니다.

```text
Create and install the local one-click app? This requires Apple Command Line Tools. [y/N] y
```

앱은 현재 Mac에서 직접 빌드되어 `~/Applications/MacDrift.app`에 설치됩니다.

### 설치 방법 2: 소스에서 직접 빌드

이 방법은 Apple Command Line Tools가 필요합니다.

```bash
xcode-select --install
```

한 줄로 소스를 내려받아 빌드하고 설치합니다.

```bash
curl -fsSL https://raw.githubusercontent.com/clusine/macdrift/main/install.sh | zsh -s -- source
```

수동 설치 방법:

```bash
git clone https://github.com/clusine/macdrift.git
cd macdrift
sudo make install
```

## 실행

### 도움말

옵션 없이 실행하거나 `--help`를 사용하면 도움말이 표시됩니다.

```bash
macdrift
macdrift --help
```

```text
Usage: macdrift [OPTION] [DEVICE]

Options:
  -r, --random       Apply a random MAC address.
  -m, --mac MAC      Apply a specific MAC address.
  -l, --local        Use a locally administered address with --random.
  -s, --show         Show the current MAC address.
  -c, --check        Check requirements without changing the network.
      --restore      Restart to restore Private Wi-Fi Address behavior.
  -v, --version      Show the version.
  -h, --help         Show this help message.

DEVICE defaults to en0 when omitted.
```

### 실행 환경 확인

네트워크 설정을 변경하지 않고 인터페이스와 실행 도구를 확인합니다.

```bash
macdrift --check
```

```text
Interface: en0
CoreWLAN helper: ready (en0)
Ready: no network settings were changed.
```

### 랜덤 MAC 주소 적용

```bash
macdrift --random
```

MacDrift는 Wi-Fi를 끄지 않고 현재 AP 연결만 해제한 뒤 첫 바이트까지 무작위인 유니캐스트 MAC 주소를 적용합니다. 변경 전과 실제 적용된 변경 후 주소가 표시됩니다.

```text
Disconnecting from the current Wi-Fi AP...
✓ Disconnected from en0.

Interface: en0

MAC address changed
Before:  aa:bb:cc:dd:ee:ff
After:   e4:11:22:33:44:55

✅ Done

📶 Reconnect to Wi-Fi from the macOS Wi-Fi menu.
```

명령이 끝나면 macOS Wi-Fi 메뉴에서 사용할 네트워크에 직접 다시 연결합니다.

권장되는 로컬 관리 주소 형식을 사용하려면 `--local` 옵션을 추가합니다.

```bash
macdrift --random --local
```

### 직접 입력한 MAC 주소 적용

6쌍의 16진수로 구성된 유니캐스트 MAC 주소를 입력합니다. 반드시 `02`로 시작할 필요는 없지만, 하드웨어에 할당된 주소와의 충돌을 피하려면 `02`, `06`, `0A`, `0E` 같은 로컬 관리 유니캐스트 시작값을 권장합니다.

```bash
macdrift --mac 02:11:22:33:44:55
```

출력과 재연결 방법은 `--random`과 같으며, `After`에는 직접 입력하여 실제 적용된 주소가 표시됩니다.

### 장치 선택

기본값인 `en0` 대신 다른 장치를 사용하려면 마지막 인자로 추가합니다.

```bash
macdrift --random en1
macdrift --mac 02:11:22:33:44:55 en1
```

장치 인자는 `--check`와 `--show`에서도 사용할 수 있습니다.

### 버전 확인

```bash
macdrift --version
```

```text
MacDrift 0.1.0
```

### MAC 주소 확인

```bash
macdrift --show
```

이 옵션은 네트워크 설정을 변경하지 않습니다.

```text
Interface: en0
Current:   02:11:22:33:44:55
```

### Private Wi-Fi Address 복구

```bash
macdrift --restore
```

```text
The Mac must restart to restore Private Wi-Fi Address behavior.
Restart now? [y/N]
```

`y`를 입력하면 Mac을 재시동하여 수동으로 적용한 MAC 주소를 초기화합니다. 그 외의 입력은 재시동을 취소합니다.

## 💡 팁과 활용

### 🖥️ 원클릭 실행 앱 만들기

설치 프로그램은 원클릭 앱을 로컬에서 빌드하여 설치할지 묻습니다.

```text
Optional one-click app:
  MacDrift.app is built locally from source on this Mac.
  No prebuilt app is downloaded, and Developer ID signing or notarization is not used.
  Apple Command Line Tools are required to build it.
Create and install the local one-click app? This requires Apple Command Line Tools. [y/N] y
```

`y`를 입력하면 현재 Mac에서 앱을 빌드하여 `~/Applications/MacDrift.app`에 설치합니다. 미리 빌드된 앱을 내려받지는 않습니다.

복제한 저장소에서 직접 만들 수도 있습니다.

```bash
make app
open ./dist/MacDrift.app
```

MacDrift 아이콘, 명령과 helper가 포함된 앱이 `./dist/MacDrift.app`에 생성됩니다. 앱을 열면 관리자 권한을 요청하고 랜덤 MAC 주소를 적용합니다. 빠르게 실행하려면 앱을 `Applications` 폴더나 Dock으로 드래그해 놓을 수 있습니다.

## ⚠️ 주의사항

- macOS의 Private Wi-Fi Address 옵션인 `Off`, `Fixed`, `Rotating`을 다시 사용하려면 Mac을 재시동해야 합니다.
- Mac을 재시동하면 수동으로 적용한 MAC 주소가 초기화되어 더 이상 유지되지 않습니다.

## 제거

저장소를 직접 복제한 경우:

```bash
cd macdrift
sudo make uninstall
```

원격 제거 명령을 사용할 수도 있습니다.

```bash
curl -fsSL https://raw.githubusercontent.com/clusine/macdrift/main/install.sh | zsh -s -- uninstall
```

## 라이선스

[MIT License](LICENSE)에 따라 배포됩니다.
