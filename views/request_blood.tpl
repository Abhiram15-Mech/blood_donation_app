% rebase("base", title="Request blood — LifeDrop", user_id=user_id, current_user=current_user, is_admin=is_admin, csrf_token=csrf_token, flashes=flashes, active=active)

<div class="container page">
  <div class="page-heading">
    <span class="eyebrow">Request blood</span>
    <h1>Submit a blood request</h1>
    <p>Provide the details below. Requests are reviewed by an administrator.</p>
  </div>
  <div class="form-card">
    % if error:
    <div class="alert error" role="alert">{{error}}</div>
    % end
    <form method="post" action="/request-blood" class="form-grid" novalidate>
      <input type="hidden" name="csrf_token" value="{{csrf_token}}">
      <label>Patient name *<input name="patient_name" value="{{values.get('patient_name', '')}}" required placeholder="Full name of patient"></label>
      <label>Required blood group *<select name="blood_group" required>
        <option value="">Select group</option>
        % for group in blood_groups:
        <option value="{{group}}" {{'selected' if values.get('blood_group') == group else ''}}>{{group}}</option>
        % end
      </select></label>
      <label>Units required *<input type="number" name="units_required" min="1" max="10000" value="{{values.get('units_required', '')}}" required></label>
      <label>Priority<select name="emergency_level">
        % for level in ["Normal", "Urgent", "Emergency"]:
        <option value="{{level}}" {{'selected' if values.get('emergency_level', 'Normal') == level else ''}}>{{level}}</option>
        % end
      </select></label>
      <label>Hospital name<input name="hospital_name" value="{{values.get('hospital_name', '')}}"></label>
      <label>Contact number<input name="contact_number" value="{{values.get('contact_number', '')}}"></label>
      <label>City<input name="city" value="{{values.get('city', '')}}"></label>
      <label>State<input name="state" value="{{values.get('state', '')}}"></label>
      <label>Required date<input type="date" name="required_date" value="{{values.get('required_date', '')}}"></label>
      <label class="full">Hospital address<textarea name="hospital_address" rows="2">{{values.get('hospital_address', '')}}</textarea></label>
      <label class="full">Additional information<textarea name="additional_information" rows="4" placeholder="Anything the review team should know">{{values.get('additional_information', '')}}</textarea></label>
      <div class="full"><button class="btn btn-primary" type="submit"><span class="btn-label" data-original="Submit request">Submit request</span></button></div>
    </form>
    <div class="demo-note">For real emergencies, contact an authorized blood bank or emergency service directly. This request is not a medical service.</div>
  </div>
</div>
