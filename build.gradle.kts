// 모든 하위 프로젝트와 모듈에 공통으로 적용할 설정을 정의하는 최상위 빌드 파일
plugins {
    alias(libs.plugins.android.application) apply false
}