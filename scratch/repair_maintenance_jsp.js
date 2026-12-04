const fs = require('fs');

const path = 'src/main/webapp/views/manager/manager-maintenance.jsp';
let content = fs.readFileSync(path, 'utf8');
let norm = content.replace(/\r\n/g, '\n');

// 1. Cut out the rogue form remnants
const markerStart = '<div class="pagination-bar" style="border-top:1px solid #e2e8f0; margin-top:16px;">';
const idxStart = norm.indexOf(markerStart);
const markerEnd = '<!-- Modal tạo lịch -->';
const idxEnd = norm.indexOf(markerEnd);

if (idxStart === -1 || idxEnd === -1) {
    console.error('Markers not found!');
    process.exit(1);
}

const cleanReportFooter = `<div class="pagination-bar" style="border-top:1px solid #e2e8f0; margin-top:16px;">
                            <span style="font-size:12.5px; color:#64748b; font-weight:600;">
                                Hiển thị dòng <strong id="report-range">1 - 5</strong> / tổng số <strong>\${fn:length(records)}</strong> bản ghi báo cáo
                            </span>
                            <div style="display:flex; gap:6px; align-items:center;">
                                <button type="button" class="btn btn-sm btn-outline" id="report-prev" onclick="changeReportPage(-1)">
                                    <i class="fa-solid fa-chevron-left"></i> Trước
                                </button>
                                <div id="report-page-buttons" style="display:flex; gap:4px;"></div>
                                <button type="button" class="btn btn-sm btn-outline" id="report-next" onclick="changeReportPage(1)">
                                    Sau <i class="fa-solid fa-chevron-right"></i>
                                </button>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>
</div>

`;

norm = norm.substring(0, idxStart) + cleanReportFooter + norm.substring(idxEnd);

// 2. Also ensure CSS styles in head are clean and cohesive
const cssStart = '<style>';
const cssEnd = '</style>';
const idxCssStart = norm.indexOf(cssStart);
const idxCssEnd = norm.indexOf(cssEnd);

if (idxCssStart !== -1 && idxCssEnd !== -1) {
    const cleanCss = `<style>
        body { font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f8fafc; color: #0f172a; margin: 0; }
        .app-container { display: flex; width: 100%; min-height: 100vh; background: #f8fafc; }
        .main-content { flex: 1; min-width: 0; display: flex; flex-direction: column; background: #f8fafc; overflow-x: hidden; }
        .topbar { height: 64px; background: #ffffff; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; padding: 0 32px; position: sticky; top: 0; z-index: 30; }
        .content-area { padding: 28px 32px 60px; max-width: 1400px; width: 100%; box-sizing: border-box; margin: 0 auto; flex: 1; }

        .page-head { display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; margin-bottom: 24px; flex-wrap: wrap; }
        .page-head h1 { font-size: 24px; font-weight: 800; color: #0f172a; margin: 0 0 6px; letter-spacing: -0.02em; }
        .page-head p { color: #64748b; font-size: 14px; margin: 0; }

        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 16px; margin-bottom: 24px; }
        .stat-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 18px 20px; display: flex; align-items: center; gap: 16px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .stat-card i { width: 48px; height: 48px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0; }
        .stat-card .val { font-size: 20px; font-weight: 800; display: block; color: #0f172a; line-height: 1.2; }
        .stat-card .lbl { color: #64748b; font-size: 13px; font-weight: 600; margin-top: 3px; }

        .due-box { background: #fffbeb; border: 1px solid #fde68a; border-radius: 12px; padding: 20px 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .due-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; background: #ffffff; border: 1px solid #fef3c7; border-radius: 8px; margin-bottom: 10px; gap: 16px; flex-wrap: wrap; }
        .due-km { font-weight: 700; color: #b45309; font-size: 12px; padding: 4px 10px; border-radius: 6px; background: #fef3c7; border: 1px solid #fde68a; display: inline-flex; align-items: center; gap: 4px; }
        .due-km.over { color: #b91c1c; background: #fee2e2; border-color: #fecaca; }

        .report-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 22px 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .toolbar { display: flex; justify-content: space-between; gap: 16px; margin-bottom: 18px; flex-wrap: wrap; align-items: center; }
        .tabs { display: flex; gap: 8px; flex-wrap: wrap; }
        .tabs a { padding: 7px 14px; border-radius: 8px; background: #f1f5f9; color: #64748b; font-weight: 600; font-size: 13px; text-decoration: none; transition: all 0.15s; display: inline-flex; align-items: center; gap: 6px; }
        .tabs a.active { background: #0f172a; color: #ffffff; }

        .search-wrap { position: relative; width: 280px; }
        .search-wrap input { width: 100%; padding: 7px 12px 7px 34px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; box-sizing: border-box; }
        .search-wrap i { position: absolute; left: 11px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 13px; }

        .table-responsive { width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; }
        table.tbl-report { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 13.5px; }
        table.tbl-report th { text-align: left; padding: 12px 14px; background: #f8fafc; color: #475569; font-weight: 700; border-bottom: 1px solid #e2e8f0; font-size: 11.5px; text-transform: uppercase; letter-spacing: 0.05em; }
        table.tbl-report td { padding: 14px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        table.tbl-report tr:hover td { background: #f8fafc; }

        .badge { display: inline-flex; align-items: center; gap: 5px; padding: 3px 8px; border-radius: 6px; font-size: 11.5px; font-weight: 700; white-space: nowrap; }
        .badge-urgent { background: #fee2e2; color: #991b1b; border: 1px solid #fecaca; }
        .badge-periodic { background: #e0f2fe; color: #0369a1; border: 1px solid #bae6fd; }
        .badge-warning { background: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .badge-info { background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; }
        .badge-success { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }

        .btn { display: inline-flex; align-items: center; justify-content: center; gap: 6px; padding: 7px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; border: 1px solid transparent; transition: all 0.15s; }
        .btn-sm { padding: 5px 10px; font-size: 12px; border-radius: 6px; }
        .btn-primary { background: #0f172a; color: #ffffff; }
        .btn-primary:hover { background: #1e293b; }
        .btn-outline { background: #ffffff; border: 1px solid #cbd5e1; color: #334155; }
        .btn-outline:hover { background: #f8fafc; border-color: #94a3b8; }
        button:disabled { opacity: 0.45; cursor: not-allowed; pointer-events: none; }

        .alert { padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-size: 13.5px; display: flex; align-items: center; gap: 10px; }
        .alert-notice { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; }
        .alert-error { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .pagination-bar { display: flex; justify-content: space-between; align-items: center; margin-top: 14px; padding-top: 12px; flex-wrap: wrap; gap: 10px; }

        /* Modal Styles */
        .modal-overlay { position: fixed; inset: 0; background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(2px); display: none; align-items: center; justify-content: center; z-index: 1000; padding: 20px; }
        .modal-dialog { background: #ffffff; border-radius: 14px; width: 100%; max-height: 90vh; overflow-y: auto; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.2); }
        .modal-header { padding: 16px 20px; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
        .modal-title { font-size: 16px; font-weight: 700; color: #0f172a; margin: 0; display: flex; align-items: center; gap: 8px; }
        .modal-close-btn { background: none; border: none; font-size: 22px; cursor: pointer; color: #64748b; line-height: 1; }
        .modal-close-btn:hover { color: #0f172a; }
        .modal-footer { display: flex; justify-content: flex-end; gap: 10px; margin-top: 20px; padding: 14px 20px; border-top: 1px solid #e2e8f0; background: #f8fafc; border-bottom-left-radius: 14px; border-bottom-right-radius: 14px; }

        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; padding: 20px; }
        .form-grid label.field { display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px; color: #334155; }
        .form-grid .full { grid-column: 1 / -1; }
        .form-control { width: 100%; padding: 8px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13.5px; box-sizing: border-box; }
        .segmented { display: flex; gap: 8px; }
        .segmented label { flex: 1; border: 1px solid #cbd5e1; border-radius: 8px; padding: 10px 12px; cursor: pointer; display: flex; gap: 8px; align-items: flex-start; }
        .segmented label:has(input:checked) { border-color: #0f172a; background: #f8fafc; }
        .segmented small { display: block; color: #64748b; font-weight: 400; font-size: 11.5px; margin-top: 2px; }

        @media (max-width: 1024px) {
            .stats-grid { grid-template-columns: repeat(2, 1fr); }
            .content-area { padding: 20px 16px 40px; }
            .topbar { padding: 0 16px; }
        }
    </style>`;
    norm = norm.substring(0, idxCssStart) + cleanCss + norm.substring(idxCssEnd + cssEnd.length);
}

const updated = norm.replace(/\r?\n/g, '\r\n');
fs.writeFileSync(path, updated, 'utf8');
console.log('Successfully repaired and beautified manager-maintenance.jsp!');
