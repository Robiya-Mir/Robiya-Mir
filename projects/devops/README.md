[← Profile](../../README.md)

# Local HTTP health check

**DevOps practice · Starter project · Homelab test pending**

A Linux machine can be running while its web service is offline. This [Bash script](check.sh) checks the service directly. It asks for the local homepage, gives the request three seconds, and checks for HTTP 200.

## Try it in Ubuntu

Use two terminals in the extracted `devops` folder. The exercise uses Bash, curl and Python 3. It needs no administrator access. The server listens only on this machine and serves an empty temporary folder.

1. In terminal A, start the test server. Leave it running.

   ```bash
   python3 -m http.server 8765 --bind 127.0.0.1 --directory "$(mktemp -d)"
   ```

2. In terminal B, run the check and display its exit code.

   ```bash
   bash check.sh
   echo "$?"
   ```

3. In A, press **Ctrl+C** to stop the test service. Repeat step 2.
4. Restart the server using step 1. Repeat step 2, then stop the server with **Ctrl+C**.

## Expected results

| Stage | Script output | Exit code |
| --- | --- | --- |
| Baseline | OK · HTTP 200 | 0 |
| Service stopped | DOWN · No complete HTTP response | 1 |
| Service restored | OK · HTTP 200 | 0 |

A response such as HTTP 503 means a server answered but the check failed. The script reports UNHEALTHY and exits with 1. A missing curl installation returns 2. A deployment script can use these codes to decide whether to continue.

## Evidence to collect

Record the actual output and exit code after each change. Crop the terminal to the results before sharing.

*Reminder for self. Compare the same check across all three stages. A failed request alone doesn’t explain why the service stopped.*

**Next experiment** · A homepage can return 200 while showing the wrong content. Add a check for an expected phrase and test both versions.
