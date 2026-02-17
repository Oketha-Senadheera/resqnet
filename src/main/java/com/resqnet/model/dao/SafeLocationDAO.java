package com.resqnet.model.dao;

import com.resqnet.model.SafeLocation;
import java.util.List;

public interface SafeLocationDAO {
    List<SafeLocation> findAll();

    int create(SafeLocation loc);

    void deleteLocationById(int id);
}
