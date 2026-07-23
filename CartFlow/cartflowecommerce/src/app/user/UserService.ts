// src/app/user/user.service.ts
import { inject, Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';
import { UserModel } from '../models/user.model';

@Injectable({ providedIn: 'root' })
export class UserService {
  private http = inject(HttpClient);
  private apiUrl = environment.apiURL + '/api/Controller';

  // GET → http://localhost:5000/api/Controller/GetUser?userId=1
  getUserById(userId: number): Observable<UserModel> {
    const params = new HttpParams().set('userId', userId);
    return this.http.get<UserModel>(`${this.apiUrl}/GetUser`, { params });
  }

  // POST → http://localhost:5000/api/Controller/CreateUser
  createUser(user: UserModel): Observable<UserModel> {
    return this.http.post<UserModel>(`${this.apiUrl}/CreateUser`, user);
  }
}