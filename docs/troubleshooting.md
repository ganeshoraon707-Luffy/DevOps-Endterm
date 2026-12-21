# Troubleshooting and Recovery

## 1. Objective

Demonstrate how to identify and resolve an Nginx configuration error safely.

## 2. Baseline Verification

Command:

    sudo nginx -t

Result: Nginx configuration syntax was valid and the test was successful.

## 3. Deliberate Failure

A temporary test configuration was created at:

    /tmp/nginx-broken-test.conf

It contained an invalid directive:

    this_is_an_invalid_directive;

The configuration test reported:

    unknown directive "this_is_an_invalid_directive"

## 4. Diagnosis

The Nginx error message identified the unsupported directive and the exact file and line number.

The failure was isolated to a temporary test file. The production Nginx configuration was not modified or reloaded.

## 5. Resolution

The temporary broken configuration was removed.

Command:

    sudo rm -f /tmp/nginx-broken-test.conf

The production configuration was tested again:

    sudo nginx -t

Result: Configuration syntax was OK and the test was successful.

## 6. Application Verification

Command:

    curl -s http://127.0.0.1/health

Observed response:

    {"application":"DevOps Server Monitor","status":"ok"}

## 7. Conclusion

The deliberate configuration failure was identified using Nginx diagnostics and safely removed. The production configuration remained valid, and the application health endpoint responded successfully.
