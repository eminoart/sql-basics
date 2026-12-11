#!/usr/bin/env python3
"""코테 채점기 흉내: 기대 출력과 내 출력을 비교해요.

사용: python3 grade.py <기대 출력 tsv> <내 출력 tsv>
  두 파일 모두 `mysql --batch`로 받은 모양(첫 줄 열 이름, 탭 구분).
  내 출력 파일이 'ERROR '로 시작하면 실행 오류로 봐요.
종료 코드: 0 통과, 1 틀렸습니다, 2 사용법 오류.

보는 차례(먼저 걸린 것 하나를 '다른 곳'으로 알려 줘요):
  열 이름·순서 → 행 수 → 정렬(같은 행들이 순서만 다름) → 값
열 이름은 대소문자를 가리지 않아요(SQL 이름 규칙과 같게).
실제 플랫폼이 이유까지 보여 주는지는 확인하지 못했어요(연습용 흉내).
"""
import sys


def read_tsv(path):
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()
    return [line.split("\t") for line in lines]


def show(row):
    return " | ".join(row)


def first_diff(expected, actual):
    for i, (want, got) in enumerate(zip(expected, actual), start=1):
        if want != got:
            return i, want, got
    return None


def grade(expected_rows, actual_rows):
    """(통과 여부, 다른 곳, 설명 줄 목록)을 돌려줘요."""
    if actual_rows and actual_rows[0][0].startswith("ERROR "):
        return False, "실행 오류", [show(actual_rows[0])]

    want_head, want = expected_rows[0], expected_rows[1:]
    if not actual_rows:
        return False, "행 수", ["내 출력이 비어 있어요(0행)."]
    got_head, got = actual_rows[0], actual_rows[1:]

    if [h.lower() for h in want_head] != [h.lower() for h in got_head]:
        return False, "열 이름·순서", [
            "기대: " + show(want_head),
            "내 출력: " + show(got_head),
        ]
    if len(want) != len(got):
        return False, "행 수", [
            f"기대: {len(want)}행",
            f"내 출력: {len(got)}행",
        ]
    diff = first_diff(want, got)
    if diff is None:
        return True, "", []
    line_no, want_row, got_row = diff
    where = "정렬" if sorted(want) == sorted(got) else "값"
    return False, where, [
        f"{line_no}행 기대: " + show(want_row),
        f"{line_no}행 내 출력: " + show(got_row),
    ]


def main(argv):
    if len(argv) != 3:
        print(__doc__.strip().splitlines()[2], file=sys.stderr)
        return 2
    passed, where, notes = grade(read_tsv(argv[1]), read_tsv(argv[2]))
    if passed:
        print("채점 결과: 통과")
        return 0
    print("채점 결과: 틀렸습니다")
    print("다른 곳: " + where)
    for note in notes:
        print("  " + note)
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
