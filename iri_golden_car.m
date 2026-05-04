function iri_result = iri_golden_car(profile)
%profile: two col containing distance and elevation (unit both in meter)

% Golden car ratio
ms = 1; 
kt = 653*ms;   
ks = 63.3*ms; 
cs = 6*ms;  
ct = 0; 
mu = 0.15*ms;
%state-space model
Mv_gold=[mu+ms ms;ms ms];
Cv_gold=[ct 0;0 cs];
Kv_gold=[kt 0;0 ks];
Pv_gold=[kt ct;0 0];
% Input: time-domain road roughness data
% Output: 
As_gold=[zeros(2) eye(2);-Mv_gold^(-1)*Kv_gold -Mv_gold^(-1)*Cv_gold];
Bs_gold=[zeros(2);Mv_gold^(-1)*Pv_gold];
Cs_gold=[0 0 0 1];
Ds_gold=[0 0];

speed_gold = 80/3.6; % m/s, 80km/hr = 49.7mph
profile_time = profile(:,1:2);
profile_time(:,2) = profile_time(:,2) - profile_time(1,2);
profile_time(:,1) = profile_time(:,1) / speed_gold;
profile_time(:,1) = profile_time(:,1) - profile_time(1,1);
window_length = round(0.25/(profile(2,1)-profile(1,1)));
window_length = 1; % turn off moving-average filter
duration = profile_time(end,1);distance = duration * speed_gold;
golden_car_out = sim('sim_golden_car','SrcWorkspace','current');
iri_result = golden_car_out.iri.data(end);

end