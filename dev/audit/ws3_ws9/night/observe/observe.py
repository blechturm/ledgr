"""CLI with a fixed console vocabulary, including on malformed input."""
import sys


from report import Refusal, evaluate


def main(action, *args):
    if action == "run":
        from capture import run
        code = run(*args)
        print("PASS" if not code else "REFUSE exit")
        return code
    if action == "check":
        evaluate(*args)
    elif action == "aggregate":
        evaluate(*args[1:], output=args[0])
    else:
        raise ValueError
    print("PASS")
    return 0


if __name__ == "__main__":
    try:
        result = main(*sys.argv[1:])
    except MemoryError:
        print("REFUSE memory")
        result = 8
    except Refusal as error:
        print("REFUSE", error)
        result = 1
    except BaseException:
        print("REFUSE record")
        result = 1
    sys.exit(result)
