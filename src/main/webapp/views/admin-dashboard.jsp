<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Portal - Dashboard Quản trị Hệ thống</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Chart.js 4.4.1 -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
    <style>
        body { font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
    </style>
</head>
<body class="flex h-screen bg-[#f8fafc] text-gray-900 overflow-hidden">
    <c:set var="adminPage" value="dashboard"/>
    <%@ include file="admin-sidebar.jspf" %>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        
        <!-- Header -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div>
                <h1 class="text-xl font-extrabold text-gray-900 tracking-tight">Bảng điều khiển Quản trị Hệ thống (Admin)</h1>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-sm font-semibold text-gray-700">${sessionScope.user != null ? sessionScope.user.fullName : 'Nguyễn Quản Trị'} (Admin)</span>
                <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase shadow-sm">
                    ${sessionScope.user != null ? fn:substring(sessionScope.user.fullName, 0, 1) : 'A'}
                </div>
            </div>
        </header>

        <!-- Content Body -->
        <div class="flex-1 overflow-y-auto p-8">
            
            <!-- 4 Thẻ KPI Thống kê Hệ thống (Căn chuẩn 4 cột trên 1 hàng) -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5 mb-8">
                <!-- Card 1: Khách hàng -->
                <div class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm hover:shadow transition-shadow flex items-center gap-4">
                    <div class="w-13 h-13 w-12 h-12 rounded-xl bg-blue-50 flex items-center justify-center text-blue-600 text-2xl shrink-0">
                        <i class="fa-solid fa-users"></i>
                    </div>
                    <div class="min-w-0 flex-1">
                        <div class="text-2xl font-extrabold text-gray-900 leading-none">
                            <fmt:formatNumber value="${totalCustomers}" type="number" />
                        </div>
                        <div class="text-sm text-gray-600 font-semibold mt-1.5 truncate">Tài khoản Khách hàng</div>
                        <div class="text-[11.5px] text-gray-400 mt-1 flex items-center gap-1">
                            <span class="inline-block w-1.5 h-1.5 rounded-full bg-blue-500"></span> Khách hàng trên ứng dụng
                        </div>
                    </div>
                </div>
                
                <!-- Card 2: Nhân viên & Quản lý -->
                <div class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm hover:shadow transition-shadow flex items-center gap-4">
                    <div class="w-12 h-12 rounded-xl bg-purple-50 flex items-center justify-center text-purple-600 text-2xl shrink-0">
                        <i class="fa-solid fa-user-tie"></i>
                    </div>
                    <div class="min-w-0 flex-1">
                        <div class="text-2xl font-extrabold text-gray-900 leading-none">
                            <fmt:formatNumber value="${totalStaffs}" type="number" />
                        </div>
                        <div class="text-sm text-gray-600 font-semibold mt-1.5 truncate">Nhân sự Nội bộ</div>
                        <div class="text-[11.5px] text-gray-400 mt-1 flex items-center gap-1">
                            <span class="inline-block w-1.5 h-1.5 rounded-full bg-purple-500"></span> Quản lý &amp; Nhân viên bãi
                        </div>
                    </div>
                </div>

                <!-- Card 3: Đội xe Hệ thống -->
                <div class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm hover:shadow transition-shadow flex items-center gap-4">
                    <div class="w-12 h-12 rounded-xl bg-amber-50 flex items-center justify-center text-amber-600 text-2xl shrink-0">
                        <i class="fa-solid fa-car-side"></i>
                    </div>
                    <div class="min-w-0 flex-1">
                        <div class="text-2xl font-extrabold text-gray-900 leading-none">
                            <fmt:formatNumber value="${totalCars}" type="number" />
                        </div>
                        <div class="text-sm text-gray-600 font-semibold mt-1.5 truncate">Tổng số xe toàn hệ thống</div>
                        <div class="text-[11.5px] text-gray-400 mt-1 flex items-center gap-1">
                            <span class="inline-block w-1.5 h-1.5 rounded-full bg-amber-500"></span> Đội xe đang khai thác
                        </div>
                    </div>
                </div>

                <!-- Card 4: Doanh thu GMV Tháng này -->
                <div class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm hover:shadow transition-shadow flex items-center gap-4">
                    <div class="w-12 h-12 rounded-xl bg-emerald-50 flex items-center justify-center text-emerald-600 text-2xl shrink-0">
                        <i class="fa-solid fa-coins"></i>
                    </div>
                    <div class="min-w-0 flex-1">
                        <div class="text-2xl font-extrabold text-emerald-600 leading-none">
                            <fmt:formatNumber value="${thisMonthGMV}" type="number" maxFractionDigits="0" /> ₫
                        </div>
                        <div class="text-sm text-gray-600 font-semibold mt-1.5 truncate">Tổng GMV (Tháng ${currentMonth})</div>
                        <div class="text-[11.5px] mt-1 flex items-center gap-1">
                            <c:choose>
                                <c:when test="${growthThisMonth != null and growthThisMonth >= 0}">
                                    <span class="text-emerald-600 font-bold inline-flex items-center gap-1">
                                        <i class="fa-solid fa-arrow-trend-up text-[11px]"></i> +${growthThisMonth}% so với T${currentMonth - 1}
                                    </span>
                                </c:when>
                                <c:when test="${growthThisMonth != null}">
                                    <span class="text-rose-600 font-bold inline-flex items-center gap-1">
                                        <i class="fa-solid fa-arrow-trend-down text-[11px]"></i> ${growthThisMonth}% so với T${currentMonth - 1}
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-gray-400">Doanh thu phát sinh kỳ này</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Khối Biểu đồ & Bảng Doanh thu Hệ thống -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-6 mb-8">
                
                <!-- Chart Toolbar Header -->
                <div class="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6 pb-5 border-b border-gray-100">
                    <div>
                        <div class="flex items-center gap-2.5">
                            <div class="w-2.5 h-6 bg-blue-600 rounded-full"></div>
                            <h2 class="text-lg font-bold text-gray-900 tracking-tight">Biểu đồ Doanh thu (GMV) Toàn Hệ thống</h2>
                        </div>
                        <p class="text-xs text-gray-500 mt-1 ml-5">
                            Theo dõi biến động và xu hướng dòng tiền đặt xe 6 tháng gần nhất (Năm ${currentYear}).
                        </p>
                    </div>
                    
                    <div class="flex items-center gap-2.5 flex-wrap">
                        <!-- Chuyển đổi dạng biểu đồ -->
                        <div class="inline-flex rounded-lg border border-gray-200 bg-gray-50 p-0.5 text-xs font-semibold">
                            <button type="button" id="btn-chart-bar" onclick="setChartType('bar')" class="px-3 py-1.5 rounded-md bg-white text-gray-900 shadow-sm transition">
                                <i class="fa-solid fa-chart-column mr-1.5 text-blue-600"></i> Dạng Cột
                            </button>
                            <button type="button" id="btn-chart-line" onclick="setChartType('line')" class="px-3 py-1.5 rounded-md text-gray-600 hover:text-gray-900 transition">
                                <i class="fa-solid fa-chart-line mr-1.5"></i> Dạng Đường
                            </button>
                        </div>

                        <!-- Dropdown kỳ lọc -->
                        <div class="relative">
                            <select class="appearance-none bg-white border border-gray-300 rounded-lg pl-3 pr-8 py-2 text-xs font-semibold text-gray-700 hover:border-gray-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-600 cursor-pointer">
                                <option>6 Tháng gần nhất (Năm ${currentYear})</option>
                            </select>
                            <i class="fa-solid fa-chevron-down absolute right-3 top-1/2 -translate-y-1/2 text-[10px] text-gray-400 pointer-events-none"></i>
                        </div>

                        <!-- Xuất Excel -->
                        <a href="${pageContext.request.contextPath}/admin?action=export" 
                           class="bg-slate-900 hover:bg-slate-800 text-white px-3.5 py-2 rounded-lg text-xs font-semibold inline-flex items-center gap-1.5 shadow-sm transition">
                            <i class="fa-solid fa-file-excel text-emerald-400"></i> Xuất Excel (CSV)
                        </a>
                    </div>
                </div>

                <!-- Dải Thống kê nhanh GMV 6 Tháng -->
                <div class="grid grid-cols-2 md:grid-cols-4 gap-4 p-4 rounded-xl bg-slate-50 border border-slate-100 mb-6">
                    <div>
                        <div class="text-[11.5px] font-semibold text-gray-500 uppercase tracking-wider">Tổng GMV 6 tháng</div>
                        <div class="text-base font-extrabold text-gray-900 mt-1">
                            <fmt:formatNumber value="${totalPeriodGMV}" type="number" maxFractionDigits="0"/> ₫
                        </div>
                    </div>
                    <div>
                        <div class="text-[11.5px] font-semibold text-gray-500 uppercase tracking-wider">Trung bình / tháng</div>
                        <div class="text-base font-extrabold text-blue-600 mt-1">
                            <fmt:formatNumber value="${avgMonthlyGMV}" type="number" maxFractionDigits="0"/> ₫
                        </div>
                    </div>
                    <div>
                        <div class="text-[11.5px] font-semibold text-gray-500 uppercase tracking-wider">Tháng cao điểm nhất</div>
                        <div class="text-base font-extrabold text-emerald-600 mt-1">
                            Tháng ${currentMonth} (<fmt:formatNumber value="${thisMonthGMV / 1000000}" type="number" maxFractionDigits="1"/> Tr)
                        </div>
                    </div>
                    <div>
                        <div class="text-[11.5px] font-semibold text-gray-500 uppercase tracking-wider">Tăng trưởng kỳ này</div>
                        <div class="text-base font-extrabold text-emerald-600 mt-1 flex items-center gap-1">
                            <i class="fa-solid fa-arrow-trend-up"></i>
                            <c:choose>
                                <c:when test="${growthThisMonth != null}">+${growthThisMonth}% (Bứt phá)</c:when>
                                <c:otherwise>Ổn định</c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

                <!-- Khu vực Biểu đồ Canvas (Chart.js) -->
                <div class="relative w-full mb-8" style="height: 310px;">
                    <canvas id="gmvChart"></canvas>
                </div>

                <!-- Bảng Chi tiết Doanh thu theo Tháng -->
                <div class="mt-8 pt-6 border-t border-gray-200">
                    <div class="flex items-center justify-between mb-4">
                        <div>
                            <h3 class="text-sm font-bold text-gray-900 flex items-center gap-2">
                                <i class="fa-solid fa-table-list text-blue-600"></i> Bảng Tổng hợp Doanh thu GMV Chi tiết
                            </h3>
                            <p class="text-xs text-gray-500 mt-0.5">Số liệu doanh thu tổng hợp từ các đơn đặt xe hợp lệ theo từng tháng</p>
                        </div>
                        <span class="text-xs font-semibold text-gray-500 bg-gray-100 px-2.5 py-1 rounded-md">
                            Kỳ báo cáo: 6 tháng gần nhất
                        </span>
                    </div>

                    <div class="overflow-x-auto rounded-lg border border-gray-200">
                        <table class="w-full text-left text-xs">
                            <thead class="bg-gray-50 text-gray-600 uppercase font-bold text-[11px] tracking-wider border-b border-gray-200">
                                <tr>
                                    <th class="py-3 px-4">Kỳ báo cáo (Tháng)</th>
                                    <th class="py-3 px-4 text-right">Doanh thu GMV (VNĐ)</th>
                                    <th class="py-3 px-4" style="width: 25%;">Tỷ trọng đóng góp</th>
                                    <th class="py-3 px-4 text-center">Tăng trưởng (MoM)</th>
                                    <th class="py-3 px-4 text-center">Đánh giá xu hướng</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-gray-100">
                                <c:forEach var="item" items="${monthlyTableData}">
                                    <tr class="hover:bg-gray-50/80 transition-colors ${item.isCurrent ? 'bg-blue-50/40 font-semibold' : ''}">
                                        <td class="py-3.5 px-4">
                                            <div class="flex items-center gap-2">
                                                <span class="font-bold text-gray-900">${item.monthName}</span>
                                                <c:if test="${item.isCurrent}">
                                                    <span class="bg-blue-600 text-white text-[10px] font-bold px-2 py-0.5 rounded-full">Hiện tại</span>
                                                </c:if>
                                            </div>
                                        </td>
                                        <td class="py-3.5 px-4 text-right font-extrabold ${item.revenue > 0 ? (item.isCurrent ? 'text-blue-700' : 'text-gray-900') : 'text-gray-400'}">
                                            <fmt:formatNumber value="${item.revenue}" type="number" maxFractionDigits="0"/> ₫
                                        </td>
                                        <td class="py-3.5 px-4">
                                            <div class="flex items-center gap-2.5">
                                                <div class="flex-1 bg-gray-200 rounded-full h-2 overflow-hidden">
                                                    <div class="h-2 rounded-full ${item.isCurrent ? 'bg-blue-600' : 'bg-slate-700'}" 
                                                         style="width: ${item.contributionPct}%;"></div>
                                                </div>
                                                <span class="text-[11px] text-gray-600 font-bold min-w-[38px] text-right">${item.contributionPct}%</span>
                                            </div>
                                        </td>
                                        <td class="py-3.5 px-4 text-center">
                                            <c:choose>
                                                <c:when test="${item.growthPct != null and item.growthPct > 0}">
                                                    <span class="inline-flex items-center gap-1 font-bold text-emerald-600 bg-emerald-50 px-2 py-0.5 rounded">
                                                        <i class="fa-solid fa-arrow-trend-up text-[10px]"></i> +${item.growthPct}%
                                                    </span>
                                                </c:when>
                                                <c:when test="${item.growthPct != null and item.growthPct < 0}">
                                                    <span class="inline-flex items-center gap-1 font-bold text-rose-600 bg-rose-50 px-2 py-0.5 rounded">
                                                        <i class="fa-solid fa-arrow-trend-down text-[10px]"></i> ${item.growthPct}%
                                                    </span>
                                                </c:when>
                                                <c:when test="${item.growthPct != null and item.growthPct == 0}">
                                                    <span class="text-gray-400 font-medium">0%</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-gray-400 font-medium">—</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="py-3.5 px-4 text-center">
                                            <c:choose>
                                                <c:when test="${item.isCurrent and item.growthPct != null and item.growthPct >= 50}">
                                                    <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-emerald-100 text-emerald-800">
                                                        <i class="fa-solid fa-fire text-[10px]"></i> Tăng trưởng mạnh
                                                    </span>
                                                </c:when>
                                                <c:when test="${item.revenue > 10000000}">
                                                    <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-blue-100 text-blue-800">
                                                        <i class="fa-solid fa-circle-check text-[10px]"></i> Doanh thu cao
                                                    </span>
                                                </c:when>
                                                <c:when test="${item.revenue > 0}">
                                                    <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-semibold bg-gray-100 text-gray-700">
                                                        Ổn định
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-gray-400 italic">Chưa phát sinh</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                            <tfoot class="bg-slate-100/80 font-bold text-gray-900 border-t-2 border-gray-300">
                                <tr>
                                    <td class="py-3 px-4">
                                        Tổng cộng (Kỳ 6 tháng)
                                    </td>
                                    <td class="py-3 px-4 text-right text-emerald-700 font-extrabold text-sm">
                                        <fmt:formatNumber value="${totalPeriodGMV}" type="number" maxFractionDigits="0"/> ₫
                                    </td>
                                    <td class="py-3 px-4">
                                        <span class="text-xs text-gray-600">100% Tổng GMV</span>
                                    </td>
                                    <td class="py-3 px-4 text-center text-xs text-blue-700">
                                        TB: <fmt:formatNumber value="${avgMonthlyGMV / 1000000}" type="number" maxFractionDigits="1"/> Tr/tháng
                                    </td>
                                    <td class="py-3 px-4 text-center">
                                        <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-emerald-600 text-white">
                                            <i class="fa-solid fa-chart-line text-[10px]"></i> Đang tăng trưởng
                                        </span>
                                    </td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </div>
            
        </div>
    </main>

    <!-- Khởi tạo Biểu đồ Chart.js -->
    <script>
        const chartLabels = ${labelsJson};
        const chartData = ${valuesJson};
        const isCurrentFlags = ${isCurrentJson};

        // Chuẩn bị màu nền & viền
        const backgroundColors = chartData.map((val, idx) => {
            return isCurrentFlags[idx] ? '#2563eb' : '#0f172a';
        });

        const hoverBackgroundColors = chartData.map((val, idx) => {
            return isCurrentFlags[idx] ? '#1d4ed8' : '#1e293b';
        });

        const ctx = document.getElementById('gmvChart').getContext('2d');
        let currentChartType = 'bar';

        let gmvChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: chartLabels,
                datasets: [{
                    label: 'Doanh thu GMV (VNĐ)',
                    data: chartData,
                    backgroundColor: backgroundColors,
                    hoverBackgroundColor: hoverBackgroundColors,
                    borderRadius: 8,
                    borderSkipped: false,
                    barPercentage: 0.55,
                    categoryPercentage: 0.7,
                    tension: 0.35,
                    borderWidth: 2,
                    borderColor: '#2563eb',
                    pointBackgroundColor: '#2563eb',
                    pointBorderColor: '#ffffff',
                    pointBorderWidth: 2,
                    pointRadius: 5,
                    pointHoverRadius: 7,
                    fill: {
                        target: 'origin',
                        above: 'rgba(37, 99, 235, 0.08)'
                    }
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                animation: {
                    duration: 600,
                    easing: 'easeOutQuart'
                },
                plugins: {
                    legend: {
                        display: false
                    },
                    tooltip: {
                        backgroundColor: '#0f172a',
                        titleColor: '#ffffff',
                        titleFont: { size: 12, weight: '700', family: 'Inter' },
                        bodyColor: '#38bdf8',
                        bodyFont: { size: 13, weight: '700', family: 'Inter' },
                        padding: 12,
                        cornerRadius: 8,
                        boxPadding: 4,
                        callbacks: {
                            label: function(context) {
                                const val = context.raw || 0;
                                return ' Doanh thu: ' + Number(val).toLocaleString('vi-VN') + ' VNĐ';
                            }
                        }
                    }
                },
                scales: {
                    x: {
                        grid: {
                            display: false,
                            drawBorder: false
                        },
                        ticks: {
                            color: '#64748b',
                            font: { size: 12, weight: '600', family: 'Inter' }
                        }
                    },
                    y: {
                        beginAtZero: true,
                        grid: {
                            color: '#f1f5f9',
                            drawBorder: false
                        },
                        ticks: {
                            color: '#64748b',
                            font: { size: 11, family: 'Inter' },
                            callback: function(value) {
                                if (value === 0) return '0 ₫';
                                if (value >= 1000000) {
                                    return (value / 1000000).toFixed(value % 1000000 === 0 ? 0 : 1) + ' Tr ₫';
                                }
                                return value.toLocaleString('vi-VN') + ' ₫';
                            }
                        }
                    }
                }
            }
        });

        function setChartType(type) {
            if (currentChartType === type) return;
            currentChartType = type;

            const btnBar = document.getElementById('btn-chart-bar');
            const btnLine = document.getElementById('btn-chart-line');

            if (type === 'bar') {
                btnBar.className = 'px-3 py-1.5 rounded-md bg-white text-gray-900 shadow-sm transition';
                btnLine.className = 'px-3 py-1.5 rounded-md text-gray-600 hover:text-gray-900 transition';
                gmvChart.config.type = 'bar';
                gmvChart.data.datasets[0].borderWidth = 0;
            } else {
                btnLine.className = 'px-3 py-1.5 rounded-md bg-white text-gray-900 shadow-sm transition';
                btnBar.className = 'px-3 py-1.5 rounded-md text-gray-600 hover:text-gray-900 transition';
                gmvChart.config.type = 'line';
                gmvChart.data.datasets[0].borderWidth = 3;
            }
            gmvChart.update();
        }
    </script>
</body>
</html>
