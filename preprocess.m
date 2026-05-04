function data = preprocess(filename)
reader = readtable(filename, 'ReadVariableNames', 0);
c= table2array(reader);
data = c(:, 5:size(c,2));
for row = 1:size(data,1) 
    data(row,:) = data(row,:) - ones(1,size(data(row,:),2))*mean(data(row,:));
end 
end
