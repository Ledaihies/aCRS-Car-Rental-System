const fs = require('fs');

const fakeHttpPath = 'src/test/java/com/swp391/acrs/controller/FakeHttp.java';
let content = fs.readFileSync(fakeHttpPath, 'utf8');
let norm = content.replace(/\r\n/g, '\n');

norm = norm.replace(
    '    int status=200; String redirect, forwardedTo, servletPath, method="GET";',
    '    int status=200; String redirect, forwardedTo, servletPath, method="GET";\n    final java.io.StringWriter responseWriter = new java.io.StringWriter();\n\n    String responseBody() { return responseWriter.toString(); }'
);

norm = norm.replace(
    '            case "setHeader" -> { headers.put((String)a[0],(String)a[1]); yield null; }\n            default -> null;',
    '            case "setHeader" -> { headers.put((String)a[0],(String)a[1]); yield null; }\n            case "getWriter" -> new java.io.PrintWriter(responseWriter);\n            case "setContentType", "setCharacterEncoding" -> null;\n            default -> null;'
);

const updated = norm.replace(/\r?\n/g, '\r\n');
fs.writeFileSync(fakeHttpPath, updated, 'utf8');
console.log('FakeHttp.java updated successfully!');
