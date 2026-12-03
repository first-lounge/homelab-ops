### 1. 문제 상황

- Proxmox 설치 및 웹UI 접속 확인한 다음날 접속 실패가 발생함

### 2. 원인 파악 과정

- 처음에는 노트북 Public IP가 바뀌어 방화벽에 막힌 것으로 의심했으나, 노트북과 미니PC의 Public IP 모두 이전과 같아 배제함
- `ping -c 3 8.8.8.8` 명령어로 네트워크 연결 여부를 확인했고, packet loss로 연결되어 있지 않다는걸 발견함
- `/etc/network/interfaces`에서 interface 설정이 static으로 되어 있는 걸 확인함
- static이라 DHCP 프로그램이 돌지 않음 → 임대 갱신 요청을 보내지 않아 임대가 만료됨 → 통신사가 연결을 끊음

### 3. 해결 및 검증

- `/etc/network/interfaces`에서 vmbr0 설정을 static → dhcp로 수정 후 `ifreload -a`로 적용

  ```
  # 변경 전
  iface vmbr0 inet static
          address x.x.x.x/24
          gateway x.x.x.x

  # 변경 후
  iface vmbr0 inet dhcp
  ```

- 적용 후 이전과 같은 Public IP를 다시 받았고, 웹UI 접속까지 확인함
- `cat /var/lib/dhcp/dhclient*.leases`로 임대 정보 확인
  ```bash
  lease {
      interface "vmbr0";
      fixed-address x.x.x.x;
      ...
      option dhcp-lease-time 3612;
      ...
      renew 4 2026/12/03 04:41:28;
      ...
      expire 4 2026/12/03 05:13:41;
  }
  ```
