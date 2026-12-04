<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng ký - ThueNhanh</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
        }
        .bg-car {
            /* Hình ảnh xe placeholder tương tự trong thiết kế */
            background-image: url('https://images.unsplash.com/photo-1617814076367-b759c7d7e738?q=80&w=1600&auto=format&fit=crop');
            background-size: cover;
            background-position: center;
        }
        /* Style cho input mật khẩu để hiển thị dấu chấm to và rõ hơn nếu người dùng nhập */
        input[type="password"] {
            letter-spacing: 0.1em;
        }
        input[type="password"]::placeholder {
            letter-spacing: normal;
        }
    </style>
</head>
<body class="flex h-screen bg-white">

    <!-- Nửa trái: Hình ảnh Cover -->
    <div class="hidden lg:flex lg:w-1/2 bg-car relative">
        <div class="absolute inset-0 bg-black bg-opacity-20"></div> <!-- Lớp phủ tối nhẹ để chữ nổi bật hơn -->
        <div class="absolute bottom-10 left-10 text-white flex items-center z-10">
            <!-- Icon Logo ô tô -->
            <svg class="w-8 h-8 mr-3" fill="currentColor" viewBox="0 0 24 24">
                <path d="M18.92 6.01C18.72 5.42 18.16 5 17.5 5h-11c-.66 0-1.21.42-1.42 1.01L3 12v8c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-1h12v1c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-8l-2.08-5.99zM6.85 7h10.29l1.04 3H5.81l1.04-3zM19 17H5v-4.66l.12-.34h13.77l.11.34V17z"/>
                <circle cx="7.5" cy="14.5" r="1.5"/>
                <circle cx="16.5" cy="14.5" r="1.5"/>
            </svg>
            <span class="text-3xl font-bold tracking-tight">ThueNhanh.</span>
        </div>
    </div>

    <!-- Nửa phải: Form đăng ký -->
    <div class="w-full lg:w-1/2 flex items-center justify-center p-8 overflow-y-auto">
        <div class="w-full max-w-md">
            
            <!-- Nút quay lại -->
            <a href="index.jsp" class="inline-flex items-center text-sm text-gray-500 hover:text-gray-900 mb-8 transition-colors">
                <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                </svg>
                Quay lại trang chủ
            </a>

            <!-- Tiêu đề -->
            <h1 class="text-3xl font-bold text-gray-900 mb-2">Đăng ký</h1>
            <p class="text-gray-500 mb-8 text-sm">Vui lòng điền thông tin để tạo tài khoản mới.</p>

            <!-- Form -->
            <form action="${pageContext.request.contextPath}/register" method="POST">
                
                <!-- Họ và tên -->
                <div class="mb-4">
                    <label for="fullName" class="block text-sm font-medium text-gray-700 mb-1">Họ và tên</label>
                    <input type="text" id="fullName" name="fullName" placeholder="Nguyễn Văn A" required
                           class="w-full px-4 py-3 border border-gray-300 rounded-md focus:outline-none focus:ring-1 focus:ring-gray-900 focus:border-gray-900">
                </div>

                <!-- Số điện thoại -->
                <div class="mb-4">
                    <label for="phone" class="block text-sm font-medium text-gray-700 mb-1">Số điện thoại</label>
                    <input type="tel" id="phone" name="phone" placeholder="0901234567" required
                           class="w-full px-4 py-3 border border-gray-300 rounded-md focus:outline-none focus:ring-1 focus:ring-gray-900 focus:border-gray-900">
                </div>

                <!-- Email -->
                <div class="mb-4">
                    <label for="email" class="block text-sm font-medium text-gray-700 mb-1">Email</label>
                    <input type="email" id="email" name="email" placeholder="name@example.com" required
                           class="w-full px-4 py-3 border border-gray-300 rounded-md focus:outline-none focus:ring-1 focus:ring-gray-900 focus:border-gray-900">
                </div>

                <!-- Mật khẩu và Xác nhận -->
                <div class="flex gap-4 mb-4">
                    <div class="w-1/2">
                        <label for="password" class="block text-sm font-medium text-gray-700 mb-1">Mật khẩu</label>
                        <input type="password" id="password" name="password" placeholder="••••••••" required
                               class="w-full px-4 py-3 border border-gray-300 rounded-md focus:outline-none focus:ring-1 focus:ring-gray-900 focus:border-gray-900">
                    </div>
                    <div class="w-1/2">
                        <label for="confirmPassword" class="block text-sm font-medium text-gray-700 mb-1">Xác nhận mật khẩu</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="••••••••" required
                               class="w-full px-4 py-3 border border-gray-300 rounded-md focus:outline-none focus:ring-1 focus:ring-gray-900 focus:border-gray-900">
                    </div>
                </div>

                <!-- Điều khoản -->
                <div class="mb-6 flex items-start">
                    <div class="flex items-center h-5">
                        <input id="terms" name="terms" type="checkbox" required
                               class="w-4 h-4 border-gray-300 rounded text-gray-900 focus:ring-gray-900">
                    </div>
                    <div class="ml-2">
                        <label for="terms" class="text-sm text-gray-600">
                            Tôi đồng ý với Điều khoản dịch vụ và Chính sách bảo mật của ThueNhanh.
                        </label>
                    </div>
                </div>

                <!-- Hiển thị lỗi hoặc thành công từ Servlet -->
                <% if (request.getAttribute("errorMessage") != null) { %>
                    <div class="mb-4 text-red-500 text-sm font-medium">
                        <%= request.getAttribute("errorMessage") %>
                    </div>
                <% } %>
                <% if (request.getAttribute("successMessage") != null) { %>
                    <div class="mb-4 text-green-600 text-sm font-medium">
                        <%= request.getAttribute("successMessage") %>
                    </div>
                <% } %>

                <!-- Nút Submit -->
                <button type="submit" 
                        class="w-full bg-[#111111] text-white font-medium py-3 px-4 rounded-md hover:bg-black transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-900">
                    Tạo tài khoản
                </button>

                <!-- HOẶC TIẾP TỤC VỚI -->
                <div class="mt-8 mb-6 flex items-center justify-center">
                    <div class="flex-grow border-t border-gray-200"></div>
                    <span class="px-4 text-sm text-gray-400 bg-white">HOẶC TIẾP TỤC VỚI</span>
                    <div class="flex-grow border-t border-gray-200"></div>
                </div>

                <a href="${pageContext.request.contextPath}/auth/google" 
                   class="w-full flex items-center justify-center gap-3 border border-gray-300 py-3 px-4 rounded-md font-medium text-gray-700 hover:bg-gray-50 transition-colors">
                    <svg class="w-5 h-5 flex-shrink-0" width="20" height="20" viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
                        <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
                        <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
                        <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>
                        <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
                        <path fill="none" d="M0 0h48v48H0z"/>
                    </svg>
                    <span>Đăng ký nhanh bằng Google</span>
                </a>

                <p class="mt-6 text-center text-sm text-gray-500">
                    Đã có tài khoản? <a href="${pageContext.request.contextPath}/login" class="font-medium text-gray-900 hover:underline">Đăng nhập</a>
                </p>
            </form>
        </div>
    </div>

</body>
</html>
