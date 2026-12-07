# homelab-ops

미니PC 한 대에 구성한 Proxmox 홈랩을 **코드로 다시 만들고**, 점검, 패치, 백업 복구 검증까지 **자동화**하는 프로젝트입니다.

## 배경

- [v1 homelab](https://github.com/first-lounge/minipc-home-lab)은 Proxmox 위에 VM과 모니터링(Prometheus·Grafana·Loki)을 수동으로 구축했습니다.
- 환경을 삭제한 뒤 다시 만들려고 하니 처음부터 수작업을 반복해야 했습니다.
- 이번에는 "언제 지워도 다시 만들 수 있고, 백업이 실제로 복원되는지 확인할 수 있는" 환경을 목표로 합니다.

## 목표

1. **재현 가능한 구축**: Proxmox 설치(수동, 문서화) 이후 VM 생성과 설정을 Ansible로 자동화합니다.
2. **점검 자동화**: 디스크 여유, 서비스 상태, 패치 대기, SSH 설정 같은 항목을 정기 점검하고 결과를 리포트로 남깁니다.
3. **안전한 패치**: VM마다 스냅샷 → 패치 → 헬스체크 순서로 한 대씩 진행하고, 실패하면 중단하고 롤백합니다.
4. **백업 복구 검증**: 백업을 임시 VM으로 복원해 부팅과 데이터를 확인하고, 실패하면 알림을 보냅니다.

## 환경

- 하드웨어: 미니PC 1대 (RAM 8GB)
- 하이퍼바이저: Proxmox VE (ext4/LVM, ZFS 미사용)
- 자동화: Ansible

| 항목                                          | 메모리                   |
| --------------------------------------------- | ------------------------ |
| Proxmox 호스트                                | 1.8GB                    |
| 관리용 VM ctl01 (Ansible 제어 노드)           | 0.5GB                    |
| 모니터링 VM (Prometheus·Grafana·Alertmanager) | 2GB                      |
| DB VM (PostgreSQL)                            | 1GB                      |
| 웹 VM (nginx)                                 | 0.75GB                   |
| 복구 테스트용 임시 VM                         | 1GB (테스트 중에만 사용) |

## 진행 상황

- [x] Proxmox 설치 및 설치 기록 (`docs/01-proxmox-install.md`)
- [x] VM 템플릿 + Ansible로 VM 생성
- [ ] Ansible로 서비스 설치 (모니터링·웹·DB)
- [ ] 점검·패치 플레이북
- [ ] 백업 및 복구 테스트 자동화
- [ ] 전체 재구축 시간 측정
