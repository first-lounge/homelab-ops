# homelab-ops

미니PC 한 대에 구성한 Proxmox 홈랩을 **코드로 다시 만들고**, 패치와 백업 복구 검증까지 **자동화**하는 프로젝트입니다.

## 배경

- [v1 homelab](https://github.com/first-lounge/minipc-home-lab)은 Proxmox 위에 VM과 모니터링(Prometheus·Grafana·Loki)을 수동으로 구축했고, 그 위에서 [중고차 시각화 서비스](https://github.com/first-lounge/usedCar-Trend)를 운영했습니다.
- 환경을 삭제한 뒤 다시 만들려고 하니 처음부터 수작업을 반복해야 했습니다.
- 이번에는 "언제 지워도 다시 만들 수 있고, 백업이 실제로 복원되는지 확인할 수 있는" 환경을 목표로 합니다.

## 목표

1. **재현 가능한 구축**: Proxmox 설치(수동, 문서화) 이후 VM 생성과 설정을 Ansible로 자동화합니다.
2. **안전한 패치**: VM마다 스냅샷 → 패치 → 헬스체크 순서로 한 대씩 진행하고, 실패하면 스냅샷으로 롤백한 뒤 중단합니다.
3. **백업 복구 검증**: DB 백업은 임시 DB에, VM 백업은 임시 VM에 복원해 원본과 행 수가 같은지 확인합니다.

## 결과

전체 VM을 삭제한 상태에서 VM 3대 생성 → 서비스 설치 → DB 복구 → 웹 배포까지 **약 12분**이 걸렸습니다.

| 단계                     | 플레이북               | 시간          |
| ------------------------ | ---------------------- | ------------- |
| VM 생성·부팅 대기        | `bootstrap_vm.yml`     | 4분 59초      |
| 모니터링·PostgreSQL 설치 | `install_services.yml` | 3분 14초      |
| DB 복구·행 수 검증       | `restore_db.yml`       | 5초           |
| 웹 앱 배포               | `deploy_web.yml`       | 2분 2초       |
| **합계 (플레이북 실행)** |                        | **10분 20초** |

- 패치(`patch_vm.yml`): 존재하지 않는 URL로 헬스체크 실패를 일부러 만들어, 스냅샷 롤백 후 나머지 VM을 패치하지 않고 멈추는 것을 확인했습니다.
- 백업(`backup_db.yml`): 복구 테스트를 통과한 백업에만 행 수 파일(.json)을 남기고, `restore_db.yml`은 이 파일이 있는 가장 최신 백업만 사용합니다.

## 환경

- 하드웨어: 미니PC 1대 (RAM 8GB)
- 하이퍼바이저: Proxmox VE (ext4/LVM, ZFS 미사용)
- 자동화: Ansible

| 항목                                          | 메모리                     |
| --------------------------------------------- | -------------------------- |
| Proxmox 호스트                                | 1.8GB                      |
| 관리용 VM ctl01 (Ansible 제어 노드)           | 0.5GB                      |
| 모니터링 VM (Prometheus·Grafana·Alertmanager) | 2GB                        |
| DB VM (PostgreSQL)                            | 1GB                        |
| 웹 VM (Streamlit)                             | 1GB                        |
| 복구 테스트용 임시 VM                         | 0.5GB (테스트 중에만 사용) |

## 진행 상황

- [x] Proxmox 설치 및 설치 기록 (`docs/01-proxmox-install.md`)
- [x] VM 템플릿 + Ansible로 VM 생성
- [x] Ansible로 서비스 설치 (모니터링·웹·DB)
- [x] 패치 플레이북
- [x] 백업 및 복구 테스트 자동화
- [x] 전체 재구축 시간 측정

## 향후 개선

- 정기 점검 플레이북 (디스크 여유, 서비스 상태, 패치 대기 등)
- 백업·복구 테스트 실패 시 알림
- 외부(S3) 백업을 통한 사본 저장
