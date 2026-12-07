import { HttpClient, HttpParams } from "@angular/common/http";
import { Injectable } from "@angular/core";
import { User } from "../model/user";
import { Observable } from "rxjs";
import { LoginUser } from "../model/loginuser";
import { environment } from "../../environments/environment";

@Injectable({
    providedIn :'root'
})
export class CommonService{
    private apiUrl = `${environment.apiURL}/api/controller`;

    constructor(private http : HttpClient){}

    createUser(user:User): Observable<any>{
        let params = new HttpParams()
        .set('UserId', (user.userId ?? 0).toString())
        .set('FirstName' ,(user.firstName))
        .set('lastName', (user.lastName))
        .set('PassWord',(user.PassWord))
        .set('Email',(user.email))
        .set('PhoneNumber',(user.phonenumber))
        .set('PredefinedUserTypeId',(user.predefinedUserTypeId))
        return this.http.post(`${this.apiUrl}/CreateUser`, null, { params });    
    }

LoginUser(login: LoginUser): Observable<any> {
    return this.http.post(`${this.apiUrl}/Login`, login);
}
}

