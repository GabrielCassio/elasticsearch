from conf_client import EsClient


def main() -> None:
    EsClient().create_client()
    return


if __name__ == "__main__":
    main()