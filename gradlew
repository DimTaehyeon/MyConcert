#!/bin/sh

#
# Copyright © 2015 the original authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# SPDX-License-Identifier: Apache-2.0
#

##############################################################################
#
#   Gradle이 생성한 POSIX용 실행 스크립트
#
#   실행 시 유의 사항
#
#   POSIX 호환 셸이 필요하므로 /bin/sh가 호환되지 않으면 다음과 같이 명령 앞에 ksh나 bash 지정
#
#           ksh Gradle
#
#       BusyBox 등 기능이 제한된 셸은 사용 불가하며 함수, 변수 확장, 명령 치환 지원 필요
#           종료 상태를 확인할 수 있는 case 등의 복합 명령과 command, set, ulimit 등의 내장 명령 지원 필요
#
#   수정 시 유의 사항
#
#   POSIX 호환성을 위해 배열 등 Bash나 Ksh에만 있는 확장 기능 사용 금지
#
#       공백으로 인수를 합칠 때 발생하는 오류와 보안 문제를 방지하기 위해 옵션을 "$@"에 순차적으로 모아 Java에 전달
#
#       DEFAULT_JVM_OPTS, JAVA_OPTS, GRADLE_OPTS의 단어 분리는 명시적으로 처리
#
#       AIX, Cygwin, Darwin, MinGW, NonStop 등 운영체제별 특성 반영
#
#   다음 Gradle 프로젝트의 Groovy 템플릿을 사용하여 스크립트 생성
#       https://github.com/gradle/gradle/blob/HEAD/platforms/jvm/plugins-application/src/main/resources/org/gradle/api/internal/plugins/unixStartScript.txt
#       Gradle 저장소 참조 https://github.com/gradle/gradle/
#
##############################################################################

# APP_HOME 설정 시도

# $0이 심볼릭 링크일 수 있으므로 실제 경로 확인
app_path=$0

# 연속으로 연결된 심볼릭 링크 처리
while
    APP_HOME=${app_path%"${app_path##*/}"}  # 경로 끝의 /를 유지하고 상위 경로가 없으면 빈 문자열 사용
    [ -h "$app_path" ]
do
    ls=$( ls -ld "$app_path" )
    link=${ls#*' -> '}
    case $link in             #(
      /*)   app_path=$link ;; #(
      *)    app_path=$APP_HOME$link ;;
    esac
done

# 일반적으로 사용하지 않는 변수
# shellcheck disable=SC2034
APP_BASE_NAME=${0##*/}
# CDPATH 설정에 대비하여 cd의 표준 출력 무시 https://github.com/gradle/gradle/issues/25036
APP_HOME=$( cd -P "${APP_HOME:-./}" > /dev/null && printf '%s\n' "$PWD" ) || exit

# 사용 가능한 최댓값을 적용하되 MAX_FD가 -1이 아니면 지정한 값 사용
MAX_FD=maximum

warn () {
    echo "$*"
} >&2

die () {
    echo
    echo "$*"
    echo
    exit 1
} >&2

# 운영체제별 지원 여부를 true 또는 false로 지정
cygwin=false
msys=false
darwin=false
nonstop=false
case "$( uname )" in                #(
  CYGWIN* )         cygwin=true  ;; #(
  Darwin* )         darwin=true  ;; #(
  MSYS* | MINGW* )  msys=true    ;; #(
  NONSTOP* )        nonstop=true ;;
esac

CLASSPATH="\\\"\\\""


# JVM을 시작할 Java 명령 결정
if [ -n "$JAVA_HOME" ] ; then
    if [ -x "$JAVA_HOME/jre/sh/java" ] ; then
        # AIX용 IBM JDK의 실행 파일은 일반적인 경로와 다른 위치에 존재
        JAVACMD=$JAVA_HOME/jre/sh/java
    else
        JAVACMD=$JAVA_HOME/bin/java
    fi
    if [ ! -x "$JAVACMD" ] ; then
        die "ERROR: JAVA_HOME is set to an invalid directory: $JAVA_HOME

Please set the JAVA_HOME variable in your environment to match the
location of your Java installation."
    fi
else
    JAVACMD=java
    if ! command -v java >/dev/null 2>&1
    then
        die "ERROR: JAVA_HOME is not set and no 'java' command could be found in your PATH.

Please set the JAVA_HOME variable in your environment to match the
location of your Java installation."
    fi
fi

# 가능한 경우 파일 디스크립터 수의 상한 확대
if ! "$cygwin" && ! "$darwin" && ! "$nonstop" ; then
    case $MAX_FD in #(
      max*)
        # POSIX sh는 ulimit -H의 동작을 정의하지 않으므로 실행 결과 확인
        # shellcheck disable=SC2039,SC3045
        MAX_FD=$( ulimit -H -n ) ||
            warn "Could not query maximum file descriptor limit"
    esac
    case $MAX_FD in  #(
      '' | soft) :;; #(
      *)
        # POSIX sh는 ulimit -n의 동작을 정의하지 않으므로 실행 결과 확인
        # shellcheck disable=SC2039,SC3045
        ulimit -n "$MAX_FD" ||
            warn "Could not set maximum file descriptor limit to $MAX_FD"
    esac
fi

# Java 명령에 전달할 명령줄 인수와 메인 클래스 이름, 다음 옵션을 역순으로 정리
#   * -classpath
#   * -D로 지정하는 앱 이름 설정
#   * 필요한 경우에만 사용하는 --module-path
#   * 환경 변수 DEFAULT_JVM_OPTS, JAVA_OPTS, GRADLE_OPTS

# Cygwin 또는 MSYS에서는 Java 실행 전에 경로를 Windows 형식으로 변환
if "$cygwin" || "$msys" ; then
    APP_HOME=$( cygpath --path --mixed "$APP_HOME" )
    CLASSPATH=$( cygpath --path --mixed "$CLASSPATH" )

    JAVACMD=$( cygpath --unix "$JAVACMD" )

    # /bin/sh에서 지원하는 기능만 사용하여 인수 변환
    for arg do
        if
            case $arg in                                #(
              -*)   false ;;                            # 기존 옵션 유지 #(
              /?*)  t=${arg#/} t=/${t%%/*}              # POSIX 파일 경로로 추정되는 인수 확인
                    [ -e "$t" ] ;;                      #(
              *)    false ;;
            esac
        then
            arg=$( cygpath --path --ignore --mixed "$arg" )
        fi
        # 인수 개수만큼 목록을 순환시켜 변환한 각 인수를 원래 위치로 복원
        #
        # for 문은 반복 전에 대상 목록을 확정하므로 위치 매개변수를 변경해도 반복 횟수와 arg 값 유지
        shift                   # 기존 인수 제거
        set -- "$@" "$arg"      # 대체 인수를 끝에 추가
    done
fi


# 기본 JVM 옵션 지정 및 JAVA_OPTS와 GRADLE_OPTS를 통한 옵션 전달 가능
DEFAULT_JVM_OPTS='"-Xmx64m" "-Xms64m"'

# Java 명령에 전달할 인수 수집
#   DEFAULT_JVM_OPTS, JAVA_OPTS, optsEnvironmentVar에서 셸 구문으로 해석될 수 있는 문자는 이스케이프 처리
#   달러 기호와 중괄호로 감싼 Hostname은 환경 변수 값으로 확장하지 않고 그대로 전달

set -- \
        "-Dorg.gradle.appname=$APP_BASE_NAME" \
        -classpath "$CLASSPATH" \
        -jar "$APP_HOME/gradle/wrapper/gradle-wrapper.jar" \
        "$@"

# xargs를 사용할 수 없으면 실행 중단
if ! command -v xargs >/dev/null 2>&1
then
    die "xargs is not available"
fi

# xargs로 따옴표가 포함된 인수 분석
#
# -n1 옵션으로 따옴표와 역슬래시를 제거하고 한 줄에 인수 하나씩 출력
#
# Bash에서의 처리 예시
#
#   readarray ARGS < <( xargs -n1 <<<"$var" ) &&
#   set -- "${ARGS[@]}" "$@"
#
# POSIX 셸에서는 위 배열 문법을 사용할 수 없으므로 sed로 각 인수의 셸 메타 문자 앞에 역슬래시 추가
# eval로 인수 간 구분을 유지하면서 이스케이프를 해제하고 전체를 하나의 set 명령으로 실행
#
# 변수 값에 줄바꿈 문자나 짝이 맞지 않는 따옴표가 있으면 정상 처리 불가
#

eval "set -- $(
        printf '%s\n' "$DEFAULT_JVM_OPTS $JAVA_OPTS $GRADLE_OPTS" |
        xargs -n1 |
        sed ' s~[^-[:alnum:]+,./:=@_]~\\&~g; ' |
        tr '\n' ' '
    )" '"$@"'

exec "$JAVACMD" "$@"
