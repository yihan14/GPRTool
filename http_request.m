function [success,res_struct] = http_request(uri_str, method, req_struct)
    contentTypeField = matlab.net.http.field.ContentTypeField('application/vnd.api+json');
    acceptField = matlab.net.http.field.AcceptField([matlab.net.http.MediaType('application/vnd.api+json')]);

    header = [acceptField contentTypeField];
    body = matlab.net.http.MessageBody(jsonencode(req_struct));
    
    if(strcmp(method, 'GET'))
        request = matlab.net.http.RequestMessage(matlab.net.http.RequestMethod.GET,header);
    elseif(strcmp(method, 'POST'))
        request = matlab.net.http.RequestMessage(matlab.net.http.RequestMethod.POST,header,body);
    else
        success = false;
        res_struct = "Only GET and POST methods are supported";
        return;
    end
    try
        options = matlab.net.http.HTTPOptions("ConnectTimeout",10);
        resp = send(request, matlab.net.URI(strcat('http://',uri_str)), options);
    catch
        success = false;
        res_struct = "Server error";
        return;
    end
    success = resp.StatusCode == matlab.net.http.StatusCode.OK;
    try
        %res_struct = resp.Body.Data;
        res_struct = jsondecode(resp.Body.Data);
    catch
        res_struct = resp.Body.Data;
    end
    
  
    % if isfield(res_struct, 'gps')
    %     disp(res_struct.gpr.data);
    %     disp(res_struct.gps); 
    %     disp(class(res_struct.gps));  
    % 
    % end
        
end
