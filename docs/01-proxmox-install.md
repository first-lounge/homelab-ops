### 1. 설치 환경

- 미니PC(RAM 8GB, 디스크 238GB)에 Proxmox VE를 설치했으며, 파일시스템은 ZFS 대신 ext4(LVM)를 선택함
- 디스크가 1개라 ZFS의 핵심 장점인 미러 기반 자동 복구를 쓸 수 없고, RAM도 VM에 최대한 남겨야 함
- 디스크 분할은 설치 기본값을 사용했고, 결과는 root 69GB, swap 7.5GB, VM 디스크 저장소(local-lvm) 141GB
- 호스트네임은 Proxmox가 노드 이름으로 써서 VM 설정 폴더와 인증서에 묶이므로, 설치 화면에서 처음부터 `proxmox.hbk`로 설정함

### 2. 네트워크 구성

- 집 회선에서 Public IP 2개를 사용함
  - Public IP ①: SK 공유기가 사용 → 노트북 등 집 기기는 공유기 뒤에서 사설 IP(`192.168.35.x`)를 받음
  - Public IP ②: SK 공유기와 거리가 멀어 벽 모뎀의 유선랜을 미니PC에 연결해서 사용
- 직접 연결된 상태이기 때문에 미니PC의 웹 관리 화면(8006)과 SSH(22)가 인터넷에 그대로 노출됨
- 따라서 방화벽에서 Public IP ①에서 오는 접속만 허용하도록 설정함
- Public IP ②는 고정이 아닌 DHCP로 받음 (이유는 트러블슈팅 문서 참고)

### 3. 방화벽

- 허용 목록 방식(Input Policy DROP)
  - Public IP ①에서 오는 8006번과 22번 포트의 패킷만 접속 가능
  - 그외는 전부 **DROP**
- 방화벽 규칙
  - Source: `local_network` alias (= Public IP ①, IP가 바뀌면 alias 값 하나만 수정하면 되도록 숫자 대신 이름을 사용)
  - Source port: X (노트북에서 랜덤으로 포트를 사용하기 때문)
  - Destination: X (Public IP ②는 통신사가 DHCP로 빌려준 IP라 모뎀 재부팅 등으로 바뀔 수 있음. in 규칙이라 목적지는 이미 미니PC이므로 비워 둠)
  - Dest. port: **22**, **8006**
- Alias
  - Proxmox의 기본 관리 허용 규칙이 내가 만든 규칙과 기본 정책(DROP)보다 먼저 적용되며, `local_network` alias가 가리키는 범위의 관리 접속(8006, 22)을 허용함
    ```
    ① 기본 관리 허용 규칙 (local_network 범위)  ← 가장 먼저
    ② 내가 만든 방화벽 규칙
    ③ 기본 정책 DROP                         ← 마지막
    ```
  - 자동으로 잡힌 범위는 Public IP ②의 대역(`180.x.x.0/24`)이라 같은 통신사의 다른 집들까지 허용됨
  - alias를 Public IP ①로 지정해 허용 범위를 좁힘 (`pve-firewall localnet`으로 적용 확인)

### 4. 한계 및 개선 방향

- Public IP ②(DHCP)가 바뀌면 /etc/hosts 수정 필요
- 접속 방법 WireGuard를 통해 VPN으로 전환 예정
