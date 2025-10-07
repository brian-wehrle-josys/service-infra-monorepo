# Demo-User Service Configuration Example

This document shows how to configure your `demo-user` service to send the required metrics to DataDog for monitoring.

## Required Metrics

Your `demo-user` service needs to send these metrics to DataDog:

### 1. Request Duration
```json
{
  "metric": "web.request.duration",
  "value": 150,
  "tags": ["service:demo-user", "method:GET", "endpoint:/api/users"],
  "timestamp": 1640995200
}
```

### 2. Request Hits (Total Requests)
```json
{
  "metric": "web.request.hits",
  "value": 1,
  "tags": ["service:demo-user", "method:GET", "endpoint:/api/users", "status_code:200"],
  "timestamp": 1640995200
}
```

### 3. Request Errors
```json
{
  "metric": "web.request.error",
  "value": 1,
  "tags": ["service:demo-user", "method:GET", "endpoint:/api/users", "status_code:500"],
  "timestamp": 1640995200
}
```

## Sample Code Examples

### Node.js/Express Example
```javascript
const StatsD = require('node-statsd');
const client = new StatsD({
  host: 'localhost',
  port: 8125,
  prefix: 'web.'
});

app.get('/api/users', (req, res) => {
  const startTime = Date.now();
  
  // Your business logic here
  processRequest()
    .then(result => {
      const duration = Date.now() - startTime;
      
      // Send metrics
      client.timing('request.duration', duration, ['service:demo-user', 'method:GET', 'endpoint:/api/users']);
      client.increment('request.hits', 1, ['service:demo-user', 'method:GET', 'endpoint:/api/users', `status_code:${res.statusCode}`]);
      
      res.json(result);
    })
    .catch(error => {
      const duration = Date.now() - startTime;
      
      // Send error metrics
      client.timing('request.duration', duration, ['service:demo-user', 'method:GET', 'endpoint:/api/users']);
      client.increment('request.error', 1, ['service:demo-user', 'method:GET', 'endpoint:/api/users', `status_code:${res.statusCode}`]);
      client.increment('request.hits', 1, ['service:demo-user', 'method:GET', 'endpoint:/api/users', `status_code:${res.statusCode}`]);
      
      res.status(500).json({ error: error.message });
    });
});
```

### Python/Flask Example
```python
from datadog import initialize, statsd
import time

# Initialize DataDog
initialize(api_key='your-api-key', app_key='your-app-key')

@app.route('/api/users')
def get_users():
    start_time = time.time()
    
    try:
        # Your business logic here
        result = process_request()
        
        duration = (time.time() - start_time) * 1000  # Convert to milliseconds
        
        # Send metrics
        statsd.timing('web.request.duration', duration, tags=['service:demo-user', 'method:GET', 'endpoint:/api/users'])
        statsd.increment('web.request.hits', 1, tags=['service:demo-user', 'method:GET', 'endpoint:/api/users', f'status_code:{200}'])
        
        return jsonify(result)
        
    except Exception as e:
        duration = (time.time() - start_time) * 1000
        
        # Send error metrics
        statsd.timing('web.request.duration', duration, tags=['service:demo-user', 'method:GET', 'endpoint:/api/users'])
        statsd.increment('web.request.error', 1, tags=['service:demo-user', 'method:GET', 'endpoint:/api/users', f'status_code:{500}'])
        statsd.increment('web.request.hits', 1, tags=['service:demo-user', 'method:GET', 'endpoint:/api/users', f'status_code:{500}'])
        
        return jsonify({'error': str(e)}), 500
```

### Go Example
```go
package main

import (
    "github.com/DataDog/datadog-go/statsd"
    "time"
)

var client, _ = statsd.New("127.0.0.1:8125")

func handleUsers(w http.ResponseWriter, r *http.Request) {
    start := time.Now()
    
    // Your business logic here
    result, err := processRequest()
    
    duration := time.Since(start).Milliseconds()
    
    if err != nil {
        // Send error metrics
        client.Timing("web.request.duration", duration, []string{"service:demo-user", "method:GET", "endpoint:/api/users"}, 1)
        client.Incr("web.request.error", []string{"service:demo-user", "method:GET", "endpoint:/api/users", "status_code:500"}, 1)
        client.Incr("web.request.hits", []string{"service:demo-user", "method:GET", "endpoint:/api/users", "status_code:500"}, 1)
        
        http.Error(w, err.Error(), 500)
        return
    }
    
    // Send success metrics
    client.Timing("web.request.duration", duration, []string{"service:demo-user", "method:GET", "endpoint:/api/users"}, 1)
    client.Incr("web.request.hits", []string{"service:demo-user", "method:GET", "endpoint:/api/users", "status_code:200"}, 1)
    
    w.Header().Set("Content-Type", "application/json")
    json.NewEncoder(w).Encode(result)
}
```

## DataDog Agent Configuration

Make sure your DataDog agent is configured to receive StatsD metrics:

```yaml
# /etc/datadog-agent/datadog.yaml
statsd_metric_namespace: ""
statsd_metric_namespace_blacklist: []
```

## Testing the Setup

1. **Start your service** with the metrics code above
2. **Generate some traffic** to your service endpoints
3. **Check DataDog** to see if metrics are appearing:
   - Go to DataDog → Metrics → Explorer
   - Search for `web.request.duration` with tag `service:demo-user`
4. **Run the validation**:
   ```bash
   ./test-config.sh
   ```
5. **Deploy the monitors**:
   ```bash
   ./deploy.sh
   ```

## Expected Monitor Queries

Once deployed, these are the queries your monitors will use:

- **Latency**: `avg:web.request.duration{service:demo-user}`
- **Error Rate**: `(sum:web.request.error{service:demo-user} / sum:web.request.hits{service:demo-user}) * 100`
- **Duration**: `avg:web.request.duration{service:demo-user}`
- **HTTP Errors**: `(sum:web.request.error{service:demo-user,status_code:4* OR 5*} / sum:web.request.hits{service:demo-user}) * 100`

## Troubleshooting

If monitors fail to create:
1. Verify your service is sending metrics with the correct tags
2. Check that the `service:demo-user` tag is present
3. Ensure metrics are being sent to the DataDog agent
4. Wait a few minutes for metrics to appear in DataDog before running Terraform
