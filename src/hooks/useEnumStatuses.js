import { useState, useEffect } from 'react';
import axios from 'axios';

function useEnumStatuses() {
  const [enumStatuses, setEnumStatuses] = useState({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStatuses = async (enumName) => {
    try {

      if (true) {
        const response = await axios.get(`http://localhost:5000/api/enum-status?enum=${enumName}`);

        setEnumStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [enumName, enumData] of Object.entries(updatedData)) {
            mergedStatuses[enumName] = {
              ...prevStatuses[enumName],
              ...enumData,
            };
          }
          return mergedStatuses;
        });
      }
        
    } catch (err) {
      setError('Failed to fetch enum statuses: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStatuses('all');
  }, []);

  const updateStatus = async (enumName, enabled) => {
    setLoading(true);
    try {
      const endpoint = enabled ? '/api/enable-enums' : '/api/disable-enums';
      const response = await axios.post(`http://localhost:5000${endpoint}`, {
        enum: enumName
      });
      

      if (response.data.error) {
        throw new Error(response.data.error);
      }

      await fetchStatuses(enumName);

      return true;
    } catch (err) {
      setError(`Failed to ${enabled ? 'enable' : 'disable'} ${enumName}: ${err.message}`);
      return false;
    } finally {
      setLoading(false);
    }
  };

  return { 
    enumStatuses,
    loading, 
    error, 
    updateStatus,
    refreshStatuses: fetchStatuses 
  };
}

export default useEnumStatuses; 