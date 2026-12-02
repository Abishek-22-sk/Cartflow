import { HttpClient, HttpParams } from "@angular/common/http";
import { Injectable } from "@angular/core";
import { User } from "../model/user";
import { Observable } from "rxjs";
import { LoginUser } from "../model/loginuser";

@Injectable({
    providedIn :'root'
})
export class CommonService{
    private apiUrl = 'https://localhost:7283/api/Controller';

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
    let params = new HttpParams()
        .set('email', login.email)
        .set('password', login.password);

    return this.http.get(`${this.apiUrl}/Login`, { params });
}
}

