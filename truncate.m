function [truncated,trun_start,trun_end] = truncate(y)
zci = @(v) find(v(:).*circshift(v(:), [-1 0]) <= 0);
zx = zci(y);
rounded = [256,512,1024,2048];
[~, idx] = min(abs(length(y)-rounded.'));
len_y = rounded(idx);
quarter = 0.25*len_y;
trun_start = zx(zx>quarter);
%trun_end = trun_start(1) + 0.3*len_y; %this truncation factor 0.3 will include the 3 layers
trun_end = trun_start(end); %this truncation factor 0.3 will include the 3 layers
[~, idx2] = min(abs(trun_end-trun_start.'));
trun_end = trun_start(idx2);
trun_start = trun_start(1);
truncated = y(trun_start(1):trun_end);
end 