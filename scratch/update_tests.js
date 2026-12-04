const fs = require('fs');

const file = 'src/test/java/com/swp391/acrs/controller/StaffMaintenanceServletTest.java';
let content = fs.readFileSync(file, 'utf8');
const isCRLF = content.includes('\r\n');
content = content.replace(/\r\n/g, '\n');

const oldMockCode = `        @Override
        public List<Map<String, Object>> listVehicles() {
            return Collections.emptyList();
        }`;

const newMockCode = `        @Override
        public List<Map<String, Object>> listVehicles() {
            return Collections.emptyList();
        }

        @Override
        public List<Map<String, Object>> inspectionDueSoon(int thresholdDays) {
            return Collections.emptyList();
        }

        int updatedInspectionVehicleId = -1;
        LocalDate updatedInspectionDate = null;
        BigDecimal updatedInspectionCost = null;

        @Override
        public boolean updateInspectionDate(int vehicleId, LocalDate newInspectionDate, BigDecimal cost, String note, Integer staffId) {
            this.updatedInspectionVehicleId = vehicleId;
            this.updatedInspectionDate = newInspectionDate;
            this.updatedInspectionCost = cost;
            return true;
        }`;

if (content.includes(oldMockCode)) {
    content = content.replace(oldMockCode, newMockCode);
    console.log('Added inspection mocks to MockMaintenanceDAO');
} else {
    console.error('Could not find oldMockCode');
}

// Add test for updateInspection
const oldEndTest = `        servlet.doPost(http.request(), http.response());

        assertEquals(15, mockDao.deletedId);
    }
}`;

const newEndTest = `        servlet.doPost(http.request(), http.response());

        assertEquals(15, mockDao.deletedId);
    }

    @Test
    void doPost_updateInspection_updatesVehicleInspectionDate() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        String token = CsrfTokens.token(http.request().getSession());
        http.params.put(CsrfTokens.PARAM, token);
        http.params.put("action", "updateInspection");
        http.params.put("vehicleId", "44");
        http.params.put("newInspectionDate", LocalDate.now().plusMonths(12).toString());
        http.params.put("cost", "340000");
        http.params.put("note", "Trung tâm đăng kiểm 29-03V");

        servlet.doPost(http.request(), http.response());

        assertEquals(44, mockDao.updatedInspectionVehicleId);
        assertEquals(LocalDate.now().plusMonths(12), mockDao.updatedInspectionDate);
        assertEquals(new BigDecimal("340000"), mockDao.updatedInspectionCost);
        assertTrue(http.redirect.contains("/staff/maintenance"));
        String flashNotice = (String) http.session.get("staffMaintenanceFlash_notice");
        assertNotNull(flashNotice);
        assertTrue(flashNotice.contains("Đã cập nhật hạn đăng kiểm mới"));
    }
}`;

if (content.includes(oldEndTest)) {
    content = content.replace(oldEndTest, newEndTest);
    console.log('Added doPost_updateInspection test');
} else {
    console.error('Could not find oldEndTest');
}

if (isCRLF) content = content.replace(/\n/g, '\r\n');
fs.writeFileSync(file, content, 'utf8');
