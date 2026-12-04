(() => {
 'use strict';
 document.querySelectorAll('[data-local-time]').forEach(el => {const date=new Date(el.dataset.localTime);if(!Number.isNaN(date.getTime()))el.textContent=date.toLocaleString('vi-VN');});
 const form=document.getElementById('inspection-form');if(!form)return;
 const checks=[...form.querySelectorAll('[data-check]')], error=document.getElementById('form-error');
 let dirty=false;
 function update(){
  document.getElementById('check-progress').textContent=`${checks.filter(c=>c.value).length} / ${checks.length} mục`;
  const odo=form.elements.odo.value,fuel=form.elements.fuel.value,warnings=[];
  if(odo!==''&&Number(odo)<Number(form.dataset.currentOdo))warnings.push('ODO thấp hơn số km đã lưu. Hãy kiểm tra lại đồng hồ.');
  if(fuel!==''&&Number(fuel)!==Number(form.dataset.currentFuel))warnings.push('Nhiên liệu khác số liệu trước đó. Hãy đối chiếu trực tiếp trước khi hoàn tất.');
  const warning=document.getElementById('reading-warning');warning.hidden=!warnings.length;warning.textContent=warnings.join(' ');
 }
 form.addEventListener('input',()=>{dirty=true;update();});form.addEventListener('change',()=>{dirty=true;update();});update();
 form.addEventListener('submit',event=>{
  if(event.submitter?.value!=='complete'){dirty=false;return;}
  const missing=[];
  if(!form.elements.odo.value||!form.elements.fuel.value)missing.push('Nhập ODO và mức nhiên liệu thực tế.');
  if(checks.some(c=>!c.value))missing.push('Ghi nhận đầy đủ 6 mục kiểm tra.');
  if(!form.elements.decision.value)missing.push('Chọn kết quả Đạt hoặc Không đạt.');
  if(form.elements.decision.value==='PASSED'&&checks.some(c=>c.value==='ISSUE'))missing.push('Xe còn mục có vấn đề, chưa thể kết luận Đạt.');
  if(form.elements.decision.value==='FAILED'&&!form.elements.reason.value.trim())missing.push('Ghi rõ lý do không đạt.');
  if(form.querySelector('[name="zone"]:checked')&&!form.elements.damage.value.trim())missing.push('Mô tả hư hại tại vị trí đã chọn.');
  if(!form.elements.confirmed.checked)missing.push('Xác nhận đã kiểm tra trực tiếp cùng khách hàng.');
  if(missing.length){event.preventDefault();error.textContent=missing.join(' ');error.hidden=false;error.scrollIntoView({behavior:'smooth',block:'center'});return;}
  error.hidden=true;dirty=false;
 });
 window.addEventListener('beforeunload',event=>{if(dirty){event.preventDefault();event.returnValue='';}});
})();
