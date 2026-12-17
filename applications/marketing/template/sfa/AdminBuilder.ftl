<div class="screenlet">
  <div class="screenlet-title-bar"><h3>Admin — Prototype Builder</h3></div>
  <div class="screenlet-body">
    <p>Create draft page and object definitions. This small demo stores them in this browser only; it does not create database entities or production screens.</p>
    <div style="display:flex;gap:2rem;flex-wrap:wrap">
      <section style="flex:1;min-width:280px">
        <h2>Pages</h2>
        <form id="pageForm">
          <div><label for="pageName">Page name</label><input id="pageName" required maxlength="80" class="form-control"/></div>
          <div><label for="pageDescription">Description</label><textarea id="pageDescription" maxlength="300" class="form-control"></textarea></div>
          <div><label for="pageObject">Object for this page</label><select id="pageObject" class="form-control"><option value="">No object selected</option></select></div>
          <div><label for="pageLayout">Page layout</label><select id="pageLayout" class="form-control"><option>One column</option><option>Header and two columns</option><option>Three columns</option></select></div>
          <div style="display:flex;gap:1rem;flex-wrap:wrap;margin-top:1rem">
            <aside style="min-width:130px"><h3>Components</h3>
              <div class="page-component" draggable="true" data-type="heading">Heading</div>
              <div class="page-component" draggable="true" data-type="text">Text block</div>
              <div class="page-component" draggable="true" data-type="button">Button</div>
              <div class="page-component" draggable="true" data-type="record-list">Record list</div>
              <div class="page-component" draggable="true" data-type="form">Form</div>
              <div class="page-component" draggable="true" data-type="metric">Metric card</div>
              <div class="page-component" draggable="true" data-type="chart">Chart</div>
              <div class="page-component" draggable="true" data-type="spacer">Spacer</div>
            </aside>
            <section style="flex:1;min-width:220px"><h3>Live page preview <small>· select a block to edit</small></h3>
              <div id="pageCanvas" aria-label="Live page preview drop zone" style="min-height:260px;background:#f3f6f9;border:2px dashed #8898aa;padding:1rem"></div>
            </section>
            <aside style="min-width:190px"><h3>Properties</h3><label for="componentLabel">Label</label><input id="componentLabel" class="form-control" disabled/><label for="componentContent">Content</label><textarea id="componentContent" class="form-control" rows="4" disabled></textarea><button type="button" id="removeSelected" class="btn btn-default" disabled>Remove selected</button></aside>
          </div>
          <p><button type="submit" class="btn btn-primary">Save page</button><button type="button" id="clearCanvas" class="btn btn-default">Clear canvas</button></p>
        </form>
        <ul id="pageList"></ul>
      </section>
      <section style="flex:1;min-width:280px">
        <h2>Objects</h2>
        <form id="objectForm">
          <div><label for="objectName">Object name</label><input id="objectName" required maxlength="80" class=" form-control"/></div>
          <div><label for="objectDescription">Description</label><textarea id="objectDescription" maxlength="300" class=" form-control"></textarea></div>
          <h3>Fields</h3><div id="objectFields"></div>
          <button type="button" id="addObjectField" class="btn btn-default">Add field</button>
          <h3>Relations</h3><div id="objectRelations"></div>
          <button type="button" id="addObjectRelation" class="btn btn-default">Add relation</button>
          <p><button type="submit" class="btn btn-primary">Create object</button></p>
        </form>
        <ul id="objectList"></ul>
      </section>
    </div>
    <section style="margin-top:2rem">
      <h2>Records</h2><p>Select an object to enter a record using its defined fields.</p>
      <label for="recordObject">Object</label><select id="recordObject" class="form-control" style="max-width:320px"><option value="">Select an object</option></select>
      <form id="recordForm"><div id="recordFields" style="display:flex;gap:1rem;flex-wrap:wrap;margin:1rem 0"></div><button type="submit" class="btn btn-primary">Save record</button></form>
      <ul id="recordList"></ul>
    </section>
    <button id="clearDefinitions" type="button" class="btn btn-default">Clear prototype data</button>
    <p id="adminMessage" role="status" aria-live="polite"></p>
  </div>
</div>
<script>
(function () {
  var storeKey = 'ofbizAdminBuilderPrototype';
  var data;
  try { data = JSON.parse(localStorage.getItem(storeKey) || '{"pages":[],"objects":[]}'); }
  catch (e) { data = { pages: [], objects: [] }; }
  if (!Array.isArray(data.pages)) data.pages = [];
  if (!Array.isArray(data.objects)) data.objects = [];
  if (!Array.isArray(data.records)) data.records = [];
  function save() { localStorage.setItem(storeKey, JSON.stringify(data)); render(); }
  function row(container, children) { var div = document.createElement('div'); div.style.cssText = 'display:flex;gap:.5rem;margin:.5rem 0;align-items:center'; children.forEach(function (child) { div.appendChild(child); }); container.appendChild(div); }
  function input(placeholder, required) { var el = document.createElement('input'); el.className = 'form-control'; el.placeholder = placeholder; el.required = !!required; return el; }
  function select(options) { var el = document.createElement('select'); el.className = 'form-control'; options.forEach(function (pair) { var option = document.createElement('option'); option.value = pair[0]; option.textContent = pair[1]; el.appendChild(option); }); return el; }
  function removeButton(container) { var button = document.createElement('button'); button.type = 'button'; button.className = 'btn btn-default'; button.textContent = 'Remove'; button.addEventListener('click', function () { container.removeChild(button.parentNode); }); return button; }
  function addField() { var name = input('Field name', true); var type = select([['text','Text'],['long-text','Long text'],['integer','Integer'],['decimal','Decimal'],['boolean','Yes / no'],['date','Date'],['datetime','Date and time'],['email','Email'],['url','URL']]); row(document.getElementById('objectFields'), [name, type, removeButton(document.getElementById('objectFields'))]); }
  function addRelation() { var label = input('Relation name', true); var choices = [['','Related object']].concat(data.objects.map(function (o) { return [o.name, o.name]; })); var target = select(choices); target.required = true; row(document.getElementById('objectRelations'), [label, target, removeButton(document.getElementById('objectRelations'))]); }
  var canvas = document.getElementById('pageCanvas');
  var draggedComponent = null;
  var selectedBlock = null;
  function selectBlock(block) {
    selectedBlock = block;
    document.getElementById('componentLabel').disabled = !block;
    document.getElementById('componentContent').disabled = !block;
    document.getElementById('removeSelected').disabled = !block;
    document.getElementById('componentLabel').value = block ? block.dataset.label : '';
    document.getElementById('componentContent').value = block ? block.dataset.content : '';
  }
  function addCanvasBlock(type, label) {
    var block = document.createElement('div'); block.className = 'canvas-component'; block.draggable = true; block.dataset.type = type; block.dataset.label = label || type.replace('-', ' '); block.dataset.content = '';
    block.style.cssText = 'background:white;border:1px solid #c9d3df;border-radius:4px;padding:1rem;margin:.5rem 0;cursor:move';
    var title = document.createElement(type === 'heading' ? 'h2' : 'strong'); title.textContent = block.dataset.label; block.appendChild(title);
    var body = document.createElement('div'); body.className = 'component-body'; body.textContent = type === 'record-list' ? 'Records will appear here' : type === 'form' ? 'Form preview · fields appear here' : type === 'chart' ? 'Chart preview' : type === 'metric' ? '—' : type === 'button' ? 'Button preview' : type === 'spacer' ? '' : 'Select this block to edit its content';
    if (type === 'button') body.className += ' btn btn-primary'; if (type === 'spacer') body.style.height = '28px'; block.appendChild(body);
    block.addEventListener('click', function () { selectBlock(block); });
    block.addEventListener('dragstart', function (event) { draggedComponent = block; event.dataTransfer.setData('text/plain', 'move'); });
    canvas.appendChild(block); selectBlock(block);
  }
  document.querySelectorAll('#pageCanvas, .page-component[draggable="true"]').forEach(function (el) {
    el.addEventListener('dragstart', function (event) { if (el !== canvas) { draggedComponent = el.classList.contains('canvas-component') ? el : null; event.dataTransfer.setData('text/plain', el.dataset.type); } });
  });
  canvas.addEventListener('dragover', function (event) { event.preventDefault(); });
  canvas.addEventListener('drop', function (event) {
    event.preventDefault();
    var target = event.target.closest('.canvas-component');
    if (draggedComponent && draggedComponent.parentNode === canvas) {
      if (target && target !== draggedComponent) canvas.insertBefore(draggedComponent, event.clientY < target.getBoundingClientRect().top + target.offsetHeight / 2 ? target : target.nextSibling);
    } else if (event.dataTransfer.getData('text/plain')) {
      addCanvasBlock(event.dataTransfer.getData('text/plain'), event.dataTransfer.getData('text/plain').replace('-', ' '));
    }
    draggedComponent = null;
  });
  document.getElementById('componentLabel').addEventListener('input', function () { if (selectedBlock) { selectedBlock.dataset.label = this.value; selectedBlock.querySelector('strong,h2').textContent = this.value; } });
  document.getElementById('componentContent').addEventListener('input', function () { if (selectedBlock) { selectedBlock.dataset.content = this.value; var body = selectedBlock.querySelector('.component-body'); if (selectedBlock.dataset.type !== 'spacer') body.textContent = this.value; } });
  document.getElementById('removeSelected').addEventListener('click', function () { if (selectedBlock) selectedBlock.remove(); selectBlock(null); });
  document.getElementById('pageForm').addEventListener('submit', function (event) {
    event.preventDefault();
    var name = document.getElementById('pageName').value.trim(); if (!name) return;
    var components = Array.from(canvas.querySelectorAll('.canvas-component')).map(function (block) { return { type: block.dataset.type, label: block.dataset.label, content: block.dataset.content }; });
    data.pages.push({ name: name, description: document.getElementById('pageDescription').value.trim(), objectName: document.getElementById('pageObject').value, layout: document.getElementById('pageLayout').value, status: 'Draft', components: components, created: new Date().toLocaleString() });
    this.reset(); canvas.replaceChildren(); save(); document.getElementById('adminMessage').textContent = 'Page layout saved.';
  });
  document.getElementById('clearCanvas').addEventListener('click', function () { canvas.replaceChildren(); });
  function renderList(id, values) {
    var list = document.getElementById(id); list.replaceChildren();
    values.forEach(function (entry, index) {
      var item = document.createElement('li');
      var title = document.createElement('strong'); title.textContent = entry.name; item.appendChild(title);
      if (entry.description) { item.appendChild(document.createTextNode(' — ' + entry.description)); }
      if (entry.components) { item.appendChild(document.createTextNode(' (' + entry.components.length + ' components)')); }
      if (entry.objectName) item.appendChild(document.createTextNode(' · ' + entry.objectName + ' page · ' + (entry.status || 'Draft')));
      var date = document.createElement('small'); date.textContent = ' (' + entry.created + ')'; item.appendChild(date); list.appendChild(item);
      if (id === 'pageList') {
        var deleteButton = document.createElement('button'); deleteButton.type = 'button'; deleteButton.className = 'btn btn-default'; deleteButton.textContent = 'Delete'; deleteButton.style.marginLeft = '.5rem';
        deleteButton.addEventListener('click', function () {
          if (!window.confirm('Delete the saved page "' + entry.name + '"?')) return;
          data.pages.splice(index, 1); save(); document.getElementById('adminMessage').textContent = 'Page deleted.';
        });
        item.appendChild(deleteButton);
      }
    });
    if (!values.length) { var empty = document.createElement('li'); empty.textContent = 'No definitions yet.'; list.appendChild(empty); }
  }
  function render() {
    renderList('pageList', data.pages); renderList('objectList', data.objects);
    ['pageObject', 'recordObject'].forEach(function (id) {
      var select = document.getElementById(id), current = select.value;
      select.replaceChildren();
      var empty = document.createElement('option'); empty.value = ''; empty.textContent = id === 'pageObject' ? 'No object selected' : 'Select an object'; select.appendChild(empty);
      data.objects.forEach(function (object) { var option = document.createElement('option'); option.value = object.name; option.textContent = object.name; select.appendChild(option); });
      if (data.objects.some(function (o) { return o.name === current; })) select.value = current;
    });
    renderRecords();
  }
  function renderRecordForm() {
    var selected = document.getElementById('recordObject').value;
    var object = data.objects.find(function (o) { return o.name === selected; });
    var fields = document.getElementById('recordFields'); fields.replaceChildren();
    if (!object) return;
    (object.fields || []).forEach(function (field, index) {
      var wrap = document.createElement('div'); wrap.style.cssText = 'min-width:180px;flex:1';
      var label = document.createElement('label'); label.textContent = field.name; label.htmlFor = 'recordField' + index; wrap.appendChild(label);
      var input = document.createElement(field.type === 'long-text' ? 'textarea' : 'input'); input.id = 'recordField' + index; input.dataset.fieldName = field.name; input.className = 'form-control';
      var typeMap = { integer: 'number', decimal: 'number', date: 'date', datetime: 'datetime-local', email: 'email', url: 'url' }; if (input.tagName === 'INPUT') input.type = typeMap[field.type] || 'text';
      if (field.type === 'boolean') { input.type = 'checkbox'; }
      wrap.appendChild(input); fields.appendChild(wrap);
    });
  }
  function renderRecords() {
    var list = document.getElementById('recordList'); list.replaceChildren();
    var objectName = document.getElementById('recordObject').value;
    var records = data.records.filter(function (r) { return r.objectName === objectName; });
    records.forEach(function (record, index) { var item = document.createElement('li'); item.textContent = record.objectName + ' #' + (index + 1) + ': ' + Object.keys(record.values).map(function (key) { return key + '=' + record.values[key]; }).join(', '); list.appendChild(item); });
    if (objectName && !records.length) { var empty = document.createElement('li'); empty.textContent = 'No records yet.'; list.appendChild(empty); }
  }
  document.getElementById('recordObject').addEventListener('change', function () { renderRecordForm(); renderRecords(); });
  document.getElementById('recordForm').addEventListener('submit', function (event) {
    event.preventDefault(); var objectName = document.getElementById('recordObject').value; if (!objectName) return;
    var values = {}; document.querySelectorAll('#recordFields [data-field-name]').forEach(function (field) { values[field.dataset.fieldName] = field.type === 'checkbox' ? field.checked : field.value; });
    data.records.push({ objectName: objectName, values: values, created: new Date().toLocaleString() }); localStorage.setItem(storeKey, JSON.stringify(data)); renderRecords(); event.target.reset();
    document.getElementById('adminMessage').textContent = 'Record saved.';
  });
  document.getElementById('addObjectField').addEventListener('click', addField);
  document.getElementById('addObjectRelation').addEventListener('click', addRelation);
  document.getElementById('objectForm').addEventListener('submit', function (event) {
    event.preventDefault();
    var fields = Array.from(document.getElementById('objectFields').children).map(function (row) { return { name: row.children[0].value.trim(), type: row.children[1].value }; });
    var relations = Array.from(document.getElementById('objectRelations').children).map(function (row) { return { name: row.children[0].value.trim(), targetObject: row.children[1].value }; });
    if (fields.some(function (f) { return !f.name; }) || relations.some(function (r) { return !r.name || !r.targetObject; })) return;
    var name = document.getElementById('objectName').value.trim();
    if (!name) return;
    data.objects.push({ name: name, description: document.getElementById('objectDescription').value.trim(), fields: fields, relations: relations, created: new Date().toLocaleString() });
    this.reset(); document.getElementById('objectFields').replaceChildren(); document.getElementById('objectRelations').replaceChildren(); save();
    document.getElementById('adminMessage').textContent = 'Object definition created.';
  });
  document.getElementById('clearDefinitions').addEventListener('click', function () {
    data = { pages: [], objects: [], records: [] }; save();
    document.getElementById('adminMessage').textContent = 'Prototype definitions cleared.';
  });
  render();
}());
</script>
