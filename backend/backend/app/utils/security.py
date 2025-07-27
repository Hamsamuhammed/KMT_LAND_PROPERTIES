---

### 6. **حماية متقدمة وRate Limit**

#### backend/app/utils/security.py

```python
from fastapi import Request, HTTPException
from starlette.status import HTTP_429_TOO_MANY_REQUESTS

requests_counter = {}

def rate_limiter(request: Request, limit=100):
    client_ip = request.client.host
    if client_ip not in requests_counter:
        requests_counter[client_ip] = 1
    else:
        requests_counter[client_ip] += 1
    if requests_counter[client_ip] > limit:
        raise HTTPException(
            status_code=HTTP_429_TOO_MANY_REQUESTS,
            detail="تم تجاوز الحد المسموح به للطلبات"
        )
