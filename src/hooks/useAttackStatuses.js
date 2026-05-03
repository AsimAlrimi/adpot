import { useState, useEffect } from 'react';
import axios from 'axios';

function useAttackStatuses() {
  const [attackStatuses, setAttackStatuses] = useState({});
  const [userStatuses, setUserStatuses] = useState({});

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchStatuses = async (attackName, userName=null) => {
    try {

      if (attackName == 'all' || !userName) {
        const response = await axios.get(`http://localhost:5000/api/attack-status?attack=${attackName}`);

        setAttackStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [attackName, attackData] of Object.entries(updatedData)) {
            mergedStatuses[attackName] = {
              ...prevStatuses[attackName],
              ...attackData,
            };
          }
          return mergedStatuses;
        });
      }

      if (userName) {
        const response = await axios.get(`http://localhost:5000/api/user-status?attack=${attackName}&user=${userName}`);
        setUserStatuses(prevStatuses => {
          const updatedData = response.data;
          const mergedStatuses = { ...prevStatuses };
          
          for (const [attackName, attackData] of Object.entries(updatedData)) {
            mergedStatuses[attackName] = {
              ...prevStatuses[attackName],
              ...attackData,
            };
          }
          return mergedStatuses;
        });
      }


        
    } catch (err) {
      setError('Failed to fetch attack statuses: ' + err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchStatuses('all', 'all');
  }, []);

  const updateStatus = async (attackName, enabled, userName = null) => {
    setLoading(true);
    try {
      const endpoint = enabled ? '/api/execute-attacks' : '/api/disable-attacks';
      const response = await axios.post(`http://localhost:5000${endpoint}`, {
        attack: attackName,
        users: userName ? userName : []
      });
      

      if (response.data.error) {
        throw new Error(response.data.error);
      }

      await fetchStatuses(attackName, userName);
      return true;
    } catch (err) {
      setError(`Failed to ${enabled ? 'enable' : 'disable'} ${attackName}${userName ? ` for user ${userName}` : ''}: ${err.message}`);
      return false;
    } finally {
      setLoading(false);
    }
  };

  return { 
    attackStatuses,
    userStatuses,
    loading, 
    error, 
    updateStatus,
    refreshStatuses: fetchStatuses 
  };
}

export default useAttackStatuses; 