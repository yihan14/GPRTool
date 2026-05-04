function data_cf = customfilter(preprocessed_data, path) %this is for signal instability issue
%reader = readtable(custom_filter_csv, 'ReadVariableNames', 0); %reading custom filter excel file
reader = csvread(path);
%custom_filter_array = table2array(reader); %transforming data into an array for manipulation
data_cf= zeros(size(preprocessed_data,1),size(preprocessed_data,2)); %creating same size array for the filtered data 
for row = 1:size(preprocessed_data,1) %for each row or A-scan 
    data_cf(row,:) = conv(preprocessed_data(row,:),reader, 'same'); %filtering by convolution and returning same size as first argument
end 
end

